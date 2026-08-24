import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/category.dart';
import '../models/product.dart';
import '../services/firestore_service.dart';

class CategoryProvider extends Notifier<List<Category>> {
  final FirestoreService _firestoreService = FirestoreService();
  String? _loadedUserId;

  String get _userId {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null || uid.isEmpty) {
      throw StateError('User is not authenticated.');
    }
    return uid;
  }

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestoreService.userCollection(_userId, 'categories');

  @override
  List<Category> build() => [];

  Future<void> loadCategories() async {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    if (currentUserId != null && _loadedUserId == currentUserId) {
      return;
    }
    try {
      final snapshot = await _collection.orderBy('updatedAt', descending: true).get();
      state = snapshot.docs.map((doc) => Category.fromJson(doc.data(), id: doc.id)).toList();
      _loadedUserId = currentUserId;
    } catch (_) {
      state = state;
    }
  }

  Future<void> addCategory(Category category) async {
    final normalizedName = category.name.trim().toLowerCase();
    final existsInState = state.any((item) => item.name.trim().toLowerCase() == normalizedName);
    if (existsInState) {
      throw StateError('Category already exists');
    }

    final previous = state;
    state = [...state, category];
    try {
      final existingSnapshot = await _collection.where('name', isEqualTo: category.name.trim()).limit(1).get();
      if (existingSnapshot.docs.isNotEmpty) {
        throw StateError('Category already exists');
      }

      await _collection.doc(category.id).set(category.toJson());
    } catch (_) {
      state = previous;
      rethrow;
    }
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
    final previous = state;
    state = state.map((category) => category.id == categoryId ? nextCategory : category).toList();
    try {
      await _collection.doc(categoryId).set(nextCategory.toJson());
    } catch (_) {
      state = previous;
      rethrow;
    }
  }

  Future<void> deleteCategory(String categoryId) async {
    final previous = state;
    state = state.where((category) => category.id != categoryId).toList();
    try {
      await _collection.doc(categoryId).delete();
    } catch (_) {
      state = previous;
      rethrow;
    }
  }

  Future<void> duplicateCategory(String categoryId) async {
    final source = state.where((category) => category.id == categoryId).firstOrNull;
    if (source == null) {
      return;
    }

    final duplicatedCategory = Category.create(
      name: '${source.name} Copy',
      products: source.products.map((product) => Product.create(name: product.name)).toList(),
    );
    await addCategory(duplicatedCategory);
  }

  Future<void> addProduct(String categoryId, Product product) async {
    final updatedCategory = state.where((category) => category.id == categoryId).firstOrNull;
    if (updatedCategory == null) {
      return;
    }

    final nextCategory = updatedCategory.copyWith(
      products: [...updatedCategory.products, product],
      updatedAt: DateTime.now(),
    );
    await _persistCategory(nextCategory);
  }

  Future<void> updateProduct(String categoryId, String productId, {String? name, bool? isSelected}) async {
    final updatedCategory = state.where((category) => category.id == categoryId).firstOrNull;
    if (updatedCategory == null) {
      return;
    }

    final nextProducts = updatedCategory.products.map((product) {
      if (product.id != productId) {
        return product;
      }
      return product.copyWith(
        name: name?.trim() ?? product.name,
        isSelected: isSelected ?? product.isSelected,
      );
    }).toList();

    final nextCategory = updatedCategory.copyWith(products: nextProducts, updatedAt: DateTime.now());
    await _persistCategory(nextCategory);
  }

  Future<void> removeProduct(String categoryId, String productId) async {
    final updatedCategory = state.where((category) => category.id == categoryId).firstOrNull;
    if (updatedCategory == null) {
      return;
    }

    final updatedProducts = updatedCategory.products.where((product) => product.id != productId).toList();
    final nextCategory = updatedCategory.copyWith(products: updatedProducts, updatedAt: DateTime.now());
    await _persistCategory(nextCategory);
  }

  Future<void> toggleProductSelection(String categoryId, String productId) async {
    final updatedCategory = state.where((category) => category.id == categoryId).firstOrNull;
    if (updatedCategory == null) {
      return;
    }

    final updatedProducts = updatedCategory.products.map((product) {
      if (product.id != productId) {
        return product;
      }
      return product.copyWith(isSelected: !product.isSelected);
    }).toList();

    final nextCategory = updatedCategory.copyWith(products: updatedProducts, updatedAt: DateTime.now());
    await _persistCategory(nextCategory);
  }

  Future<void> reorderProducts(String categoryId, int oldIndex, int newIndex) async {
    final updatedCategory = state.where((category) => category.id == categoryId).firstOrNull;
    if (updatedCategory == null) {
      return;
    }

    final updatedProducts = [...updatedCategory.products];
    if (oldIndex < newIndex) {
      newIndex -= 1;
    }
    final product = updatedProducts.removeAt(oldIndex);
    updatedProducts.insert(newIndex, product);

    final nextCategory = updatedCategory.copyWith(products: updatedProducts, updatedAt: DateTime.now());
    await _persistCategory(nextCategory);
  }

  Future<void> _persistCategory(Category category) async {
    final previous = state;
    state = state.map((item) => item.id == category.id ? category : item).toList();
    try {
      await _collection.doc(category.id).set(category.toJson());
    } catch (_) {
      state = previous;
      rethrow;
    }
  }

  List<Category> search(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) {
      return state;
    }

    return state.where((category) => category.name.toLowerCase().contains(normalized)).toList();
  }
}

extension on Iterable<Category> {
  Category? get firstOrNull => isEmpty ? null : first;
}

final categoryProvider = NotifierProvider<CategoryProvider, List<Category>>(CategoryProvider.new);
