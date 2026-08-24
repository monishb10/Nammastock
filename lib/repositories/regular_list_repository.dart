import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/regular_item.dart';
import '../services/firestore_service.dart';

/// Repository for user-scoped Regular List items.
class RegularListRepository {
  RegularListRepository({FirestoreService? firestoreService})
      : _firestoreService = firestoreService ?? FirestoreService();

  final FirestoreService _firestoreService;

  CollectionReference<Map<String, dynamic>> regularItemsFor(String userId) {
    return _firestoreService.userCollection(userId, 'regular_lists');
  }

  Stream<List<RegularItem>> streamRegularItems(String userId) {
    return regularItemsFor(userId)
        .orderBy('order', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => RegularItem.fromJson(doc.data()))
            .toList());
  }

  Future<void> addRegularItem(String userId, RegularItem item) async {
    await regularItemsFor(userId).doc(item.id).set(item.toJson());
  }

  Future<List<RegularItem>> fetchRegularItems(String userId) async {
    final snapshot = await regularItemsFor(userId).orderBy('order').get();
    return snapshot.docs.map((doc) => RegularItem.fromJson(doc.data())).toList();
  }

  Future<void> updateRegularItem(String userId, RegularItem item) async {
    await regularItemsFor(userId).doc(item.id).set(item.toJson(), SetOptions(merge: true));
  }

  Future<void> deleteRegularItem(String userId, String itemId) async {
    await regularItemsFor(userId).doc(itemId).delete();
  }

  Future<void> clearRegularItems(String userId) async {
    final snapshot = await regularItemsFor(userId).get();
    if (snapshot.docs.isEmpty) {
      return;
    }

    final batch = regularItemsFor(userId).firestore.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  Future<void> syncOrder(String userId, List<RegularItem> items) async {
    final batch = regularItemsFor(userId).firestore.batch();
    for (var index = 0; index < items.length; index++) {
      final item = items[index].copyWith(order: index);
      final docRef = regularItemsFor(userId).doc(item.id);
      batch.set(docRef, item.toJson(), SetOptions(merge: true));
    }
    await batch.commit();
  }
}
