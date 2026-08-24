import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/bill_image_model.dart';
import '../services/firestore_service.dart';

class BillImageRepository {
  BillImageRepository({FirestoreService? firestoreService}) : _firestoreService = firestoreService ?? FirestoreService();

  final FirestoreService _firestoreService;

  CollectionReference<Map<String, dynamic>> billCategoryImagesFor(String userId, String categoryId) {
    return _firestoreService
        .userCollection(userId, 'bill_categories')
        .doc(categoryId)
        .collection('images');
  }

  Future<List<BillImageModel>> getImagesForCategory(String userId, String categoryId) async {
    final snapshot = await billCategoryImagesFor(userId, categoryId)
        .orderBy('uploadedAt', descending: true)
        .get();
    return snapshot.docs
        .map((doc) => BillImageModel.fromJson(doc.data(), id: doc.id))
        .toList();
  }

  Stream<List<BillImageModel>> streamImagesForCategory(String userId, String categoryId) {
    return billCategoryImagesFor(userId, categoryId)
        .orderBy('uploadedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => BillImageModel.fromJson(doc.data(), id: doc.id))
            .toList());
  }

  Future<void> createImage(String userId, String categoryId, BillImageModel image) async {
    await billCategoryImagesFor(userId, categoryId).doc(image.id).set(image.toJson());
  }

  Future<BillImageModel?> getLatestImage(String userId, String categoryId) async {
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

  Future<void> deleteImage(String userId, String categoryId, String imageId) async {
    await billCategoryImagesFor(userId, categoryId).doc(imageId).delete();
  }
}
