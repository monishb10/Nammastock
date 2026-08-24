import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/bill_category_model.dart';
import '../models/bill_image_model.dart';
import '../services/firestore_service.dart';

/// Repository for bill category CRUD operations scoped under a user document.
class BillCategoryRepository {
  BillCategoryRepository({FirestoreService? firestoreService}) : _firestoreService = firestoreService ?? FirestoreService();

  final FirestoreService _firestoreService;

  CollectionReference<Map<String, dynamic>> billCategoriesFor(String userId) {
    return _firestoreService.userCollection(userId, 'bill_categories');
  }

  CollectionReference<Map<String, dynamic>> billCategoryImagesFor(String userId, String categoryId) {
    return _firestoreService.userCollection(userId, 'bill_categories').doc(categoryId).collection('images');
  }

  Future<List<BillCategoryModel>> getCategories(String userId) async {
    final snapshot = await billCategoriesFor(userId).orderBy('createdAt', descending: true).get();
    final categories = snapshot.docs
        .map((doc) => BillCategoryModel.fromJson(doc.data(), id: doc.id))
        .toList();

    final withLatestImage = <_CategoryWithLatestImage>[];
    for (final category in categories) {
      final latestImage = await _getLatestImage(userId, category.id);
      withLatestImage.add(_CategoryWithLatestImage(category: category, latestImage: latestImage));
    }

    withLatestImage.sort((a, b) {
      final aTime = a.latestImage?.uploadedAt ?? a.category.createdAt;
      final bTime = b.latestImage?.uploadedAt ?? b.category.createdAt;
      return bTime.compareTo(aTime);
    });

    return withLatestImage.map((item) => item.category).toList();
  }

  Future<void> createCategory(String userId, BillCategoryModel category) async {
    final normalizedName = category.categoryName.trim().toLowerCase();
    final existing = await billCategoriesFor(userId)
        .where('categoryNameLower', isEqualTo: normalizedName)
        .limit(1)
        .get();
    if (existing.docs.isNotEmpty) {
      throw StateError('Category already exists');
    }

    await billCategoriesFor(userId).doc(category.id).set(category.toJson());
  }

  Future<void> updateCategory(String userId, BillCategoryModel category) async {
    await billCategoriesFor(userId).doc(category.id).set(category.toJson(), SetOptions(merge: true));
  }

  Future<void> deleteCategory(String userId, String categoryId) async {
    final batch = FirebaseFirestore.instance.batch();
    final imagesSnapshot = await billCategoryImagesFor(userId, categoryId).get();

    for (final imageDoc in imagesSnapshot.docs) {
      batch.delete(imageDoc.reference);
    }

    batch.delete(billCategoriesFor(userId).doc(categoryId));
    await batch.commit();
  }

  Future<BillImageModel?> _getLatestImage(String userId, String categoryId) async {
    final snapshot = await billCategoryImagesFor(userId, categoryId)
        .orderBy('uploadedAt', descending: true)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) {
      return null;
    }

    final doc = snapshot.docs.first;
    return BillImageModel.fromJson(doc.data(), id: doc.id);
  }
}

class _CategoryWithLatestImage {
  const _CategoryWithLatestImage({required this.category, required this.latestImage});

  final BillCategoryModel category;
  final BillImageModel? latestImage;
}
