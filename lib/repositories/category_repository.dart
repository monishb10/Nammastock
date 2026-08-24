import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/category.dart';
import '../services/firestore_service.dart';

/// Repository for category CRUD operations scoped under a user document.
class CategoryRepository {
  CategoryRepository({FirestoreService? firestoreService}) : _firestoreService = firestoreService ?? FirestoreService();

  final FirestoreService _firestoreService;

  CollectionReference<Map<String, dynamic>> categoriesFor(String userId) {
    return _firestoreService.userCollection(userId, 'categories');
  }

  Future<List<Category>> fetchCategories(String userId) async {
    final snapshot = await categoriesFor(userId).where('isDeleted', isEqualTo: false).orderBy('updatedAt', descending: true).get();
    return snapshot.docs.map((doc) => Category.fromJson(doc.data(), id: doc.id)).toList();
  }

  Stream<List<Category>> streamCategories(String userId) {
    return categoriesFor(userId).where('isDeleted', isEqualTo: false).orderBy('updatedAt', descending: true).snapshots().map(
          (snapshot) => snapshot.docs.map((doc) => Category.fromJson(doc.data(), id: doc.id)).toList(),
        );
  }

  Future<void> createCategory(String userId, Category category) async {
    final normalizedName = category.name.trim().toLowerCase();
    final existing = await categoriesFor(userId).where('nameLower', isEqualTo: normalizedName).limit(1).get();
    if (existing.docs.isNotEmpty) {
      throw StateError('Category already exists');
    }

    await categoriesFor(userId).doc(category.id).set(category.toJson());
  }

  Future<void> updateCategory(String userId, Category category) async {
    await categoriesFor(userId).doc(category.id).set(category.toJson(), SetOptions(merge: true));
  }

  Future<void> deleteCategory(String userId, String categoryId) async {
    await categoriesFor(userId).doc(categoryId).update({'isDeleted': true, 'updatedAt': Timestamp.now()});
  }
}
