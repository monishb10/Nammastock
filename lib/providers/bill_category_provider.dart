import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/bill_category.dart';
import '../services/firestore_service.dart';

class BillCategoryProvider extends Notifier<List<BillCategory>> {
  final FirestoreService _firestoreService = FirestoreService();

  String get _userId {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null || uid.isEmpty) {
      throw StateError('User is not authenticated.');
    }
    return uid;
  }

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestoreService.userCollection(_userId, 'bill_categories');

  @override
  List<BillCategory> build() => [];

  Future<void> loadCategories() async {
    try {
      final snapshot = await _collection.orderBy('updatedAt', descending: true).get();
      state = snapshot.docs.map((doc) => BillCategory.fromJson(doc.data(), id: doc.id)).toList();
    } catch (_) {
      state = state;
    }
  }

  Future<void> addCategory(BillCategory category) async {
    final normalizedName = category.name.trim().toLowerCase();
    final existsInState = state.any((item) => item.name.trim().toLowerCase() == normalizedName);
    if (existsInState) {
      throw StateError('Category already exists');
    }

    try {
      final existingSnapshot = await _collection.where('nameLower', isEqualTo: normalizedName).limit(1).get();
      if (existingSnapshot.docs.isNotEmpty) {
        throw StateError('Category already exists');
      }

      await _collection.doc(category.id).set(category.toJson());
    } catch (_) {
      rethrow;
    }

    state = [...state, category];
  }

  Future<void> updateCategory(String categoryId, {String? name}) async {
    final updatedCategory = state.where((category) => category.id == categoryId).firstOrNull;
    if (updatedCategory == null) {
      return;
    }

    final nextCategory = updatedCategory.copyWith(
      name: name?.trim() ?? updatedCategory.name,
      updatedAt: DateTime.now(),
    );
    try {
      await _collection.doc(categoryId).set(nextCategory.toJson());
    } catch (_) {}
    state = state.map((category) => category.id == categoryId ? nextCategory : category).toList();
  }

  Future<void> deleteCategory(String categoryId) async {
    try {
      await _collection.doc(categoryId).delete();
    } catch (_) {}
    state = state.where((category) => category.id != categoryId).toList();
  }
}

extension on Iterable<BillCategory> {
  BillCategory? get firstOrNull => isEmpty ? null : first;
}

final billCategoryProvider = NotifierProvider<BillCategoryProvider, List<BillCategory>>(BillCategoryProvider.new);
