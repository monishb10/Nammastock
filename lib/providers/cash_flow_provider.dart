import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/cash_flow_model.dart';

class CashFlowProvider {
  CashFlowProvider({FirebaseFirestore? firestore}) : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  String get _userId {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null || userId.isEmpty) {
      throw StateError('User is not authenticated.');
    }
    return userId;
  }

  CollectionReference<Map<String, dynamic>> get _collection => _firestore.collection('users').doc(_userId).collection('cash_flow');

  Stream<List<CashFlowModel>> watchEntries() {
    return _collection.orderBy('createdAt', descending: true).snapshots().map((snapshot) => snapshot.docs
        .map((doc) => CashFlowModel.fromJson(doc.data(), id: doc.id))
        .toList());
  }

  Future<void> addEntry(CashFlowModel entry) async {
    await _collection.doc(entry.id).set(entry.toJson());
  }

  Future<void> updateAmount(String entryId, double amount) async {
    await _collection.doc(entryId).update({'amount': amount});
  }

  Future<void> removeEntry(String entryId) async {
    await _collection.doc(entryId).delete();
  }
}

final cashFlowProvider = Provider<CashFlowProvider>((ref) => CashFlowProvider());
