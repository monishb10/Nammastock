import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/product.dart';
import '../models/regular_item.dart';
import '../repositories/regular_list_repository.dart';

class RegularListProvider extends Notifier<List<RegularItem>> {
  final RegularListRepository _repository = RegularListRepository();
  StreamSubscription<User?>? _authSubscription;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _itemsSubscription;

  @override
  List<RegularItem> build() {
    _subscribeToCurrentUser();
    return [];
  }

  void _subscribeToCurrentUser() {
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((user) {
      _itemsSubscription?.cancel();
      if (user == null) {
        state = [];
        return;
      }

      _itemsSubscription = _repository.regularItemsFor(user.uid).orderBy('order').snapshots().listen(
            (snapshot) => state = snapshot.docs
                .map((doc) => RegularItem.fromJson(doc.data()))
                .toList(),
          );
    });

    ref.onDispose(() {
      _authSubscription?.cancel();
      _itemsSubscription?.cancel();
    });
  }

  Future<void> addItem(String name, {num? quantity, String unit = ''}) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return;
    }

    final item = RegularItem.create(name: trimmed, order: state.length, quantity: quantity, unit: unit);
    final previous = state;
    state = [...state, item];
    try {
      await _repository.addRegularItem(uid, item);
    } catch (_) {
      state = previous;
      rethrow;
    }
  }

  Future<List<RegularItem>> getItems() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return const [];
    }
    return _repository.fetchRegularItems(uid);
  }

  void addProducts(List<Product> products) async {
    final normalized = products.where((product) => product.name.trim().isNotEmpty).toList();
    if (normalized.isEmpty) {
      return;
    }

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return;
    }

    final startOrder = state.length;
    final newItems = normalized
        .asMap()
        .entries
        .map((entry) => RegularItem.create(name: entry.value.name, order: startOrder + entry.key))
        .toList();

    for (final item in newItems) {
      await _repository.addRegularItem(uid, item);
    }
  }

  Future<void> toggleItem(String id) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return;
    }

    final existing = state.firstWhere((item) => item.id == id, orElse: () => RegularItem(id: '', name: '', createdAt: DateTime.now()));
    if (existing.id.isEmpty) {
      return;
    }

    final previous = state;
    final updatedItem = existing.copyWith(isChecked: !existing.isChecked);
    state = state.map((item) => item.id == id ? updatedItem : item).toList();
    try {
      await _repository.updateRegularItem(uid, updatedItem);
    } catch (_) {
      state = previous;
      rethrow;
    }
  }

  Future<void> deleteItem(String id) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return;
    }

    final previous = state;
    state = state.where((item) => item.id != id).toList();
    try {
      await _repository.deleteRegularItem(uid, id);
    } catch (_) {
      state = previous;
      rethrow;
    }
  }

  Future<void> updateItem(String id, {String? name, num? quantity, String? unit, bool? isChecked}) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return;
    }

    final existing = state.firstWhere(
      (item) => item.id == id,
      orElse: () => RegularItem(id: '', name: '', createdAt: DateTime.now()),
    );
    if (existing.id.isEmpty) {
      return;
    }

    final previous = state;
    final updatedItem = existing.copyWith(
      name: name,
      quantity: quantity,
      unit: unit,
      isChecked: isChecked,
    );
    state = state.map((item) => item.id == id ? updatedItem : item).toList();
    try {
      await _repository.updateRegularItem(uid, updatedItem);
    } catch (_) {
      state = previous;
      rethrow;
    }
  }

  Future<void> clear() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      state = [];
      return;
    }

    final previous = state;
    state = [];
    try {
      await _repository.clearRegularItems(uid);
    } catch (_) {
      state = previous;
      rethrow;
    }
  }

  void reorderItems(int oldIndex, int newIndex) async {
    if (oldIndex < newIndex) {
      newIndex -= 1;
    }

    final updated = [...state];
    final item = updated.removeAt(oldIndex);
    updated.insert(newIndex, item);
    state = updated;

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return;
    }

    await _repository.syncOrder(uid, updated);
  }

  Future<void> reorderItemsById(List<String> itemIds) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null || itemIds.length != state.length) {
      return;
    }

    final itemsById = {for (final item in state) item.id: item};
    final reordered = itemIds.map((id) => itemsById[id]).whereType<RegularItem>().toList();
    if (reordered.length != state.length) {
      return;
    }

    state = reordered;
    await _repository.syncOrder(uid, reordered);
  }
}

final regularListProvider = NotifierProvider<RegularListProvider, List<RegularItem>>(RegularListProvider.new);
