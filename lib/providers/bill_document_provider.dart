import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/bill_document.dart';
import '../services/firestore_service.dart';

class BillDocumentProvider extends Notifier<List<BillDocument>> {
  final FirestoreService _firestoreService = FirestoreService();

  String get _userId {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null || uid.isEmpty) {
      throw StateError('User is not authenticated.');
    }
    return uid;
  }

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestoreService.userCollection(_userId, 'bills');

  @override
  List<BillDocument> build() => [];

  Future<void> loadBills() async {
    try {
      final snapshot = await _collection.orderBy('createdAt', descending: true).get();
      state = snapshot.docs.map((doc) => BillDocument.fromJson(doc.data(), id: doc.id)).toList();
    } catch (_) {
      state = state;
    }
  }

  Future<void> addBill(BillDocument bill) async {
    try {
      await _collection.doc(bill.id).set(bill.toJson());
      state = [bill, ...state];
    } catch (_) {
      rethrow;
    }
  }
}

final billDocumentProvider = NotifierProvider<BillDocumentProvider, List<BillDocument>>(BillDocumentProvider.new);
