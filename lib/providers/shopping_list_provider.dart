import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/product.dart';
import '../models/shopping_list.dart';
import '../repositories/shopping_list_repository.dart';

class ShoppingListProvider extends AsyncNotifier<List<ShoppingListModel>> {
  final ShoppingListRepository _repository = ShoppingListRepository();

  @override
  FutureOr<List<ShoppingListModel>> build() async {
    return _repository.fetchLists();
  }

  Future<List<ShoppingListModel>> getLists() async {
    return _repository.fetchLists();
  }

  Future<void> createList(ShoppingListModel list) async {
    final previous = state;
    final currentLists = state is AsyncData<List<ShoppingListModel>>
        ? (state as AsyncData<List<ShoppingListModel>>).value
        : const <ShoppingListModel>[];
    state = AsyncValue.data([...currentLists, list]);

    try {
      await _repository.createList(list);
    } catch (e, stackTrace) {
      debugPrint('================================');
      debugPrint('SHOPPING LIST SAVE ERROR');
      debugPrint(e.toString());
      debugPrint(stackTrace.toString());
      debugPrint('================================');

      state = previous;
      rethrow;
    }
  }

  Future<void> updateList(ShoppingListModel list) async {
    final previous = state;
    final currentLists = state is AsyncData<List<ShoppingListModel>>
        ? (state as AsyncData<List<ShoppingListModel>>).value
        : const <ShoppingListModel>[];
    state = AsyncValue.data(currentLists.map((item) => item.id == list.id ? list : item).toList());

    try {
      await _repository.updateList(list);
    } catch (e, stackTrace) {
      debugPrint('================================');
      debugPrint('SHOPPING LIST UPDATE ERROR');
      debugPrint(e.toString());
      debugPrint(stackTrace.toString());
      debugPrint('================================');

      state = previous;
      rethrow;
    }
  }

  Future<void> updateListOptimistic(ShoppingListModel list) async {
    try {
      if (state is! AsyncData<List<ShoppingListModel>>) {
        return;
      }
      final currentLists = (state as AsyncData<List<ShoppingListModel>>).value;
      final updatedLists = currentLists.map((l) => l.id == list.id ? list : l).toList();
      state = AsyncValue.data(updatedLists);
      await _repository.updateList(list);
    } catch (e, stackTrace) {
      debugPrint('================================');
      debugPrint('SHOPPING LIST OPTIMISTIC UPDATE ERROR');
      debugPrint(e.toString());
      debugPrint(stackTrace.toString());
      debugPrint('================================');
    }
  }

  Future<void> appendItems(ShoppingListModel list, List<Product> products) async {
    try {
      final existingNames = list.items.map((item) => item.toLowerCase()).toSet();
      final uniqueProducts = products.fold<List<Product>>([], (acc, product) {
        if (!acc.any((item) => item.name.toLowerCase() == product.name.toLowerCase())) {
          acc.add(product);
        }
        return acc;
      });
      final newProducts = uniqueProducts.where((product) => !existingNames.contains(product.name.toLowerCase())).toList();
      if (newProducts.isEmpty) {
        return;
      }

      final updatedItems = [...list.items, ...newProducts.map((product) => product.name)];
      final updatedItemDetails = [
        ...list.itemDetails,
        ...newProducts.map(
          (product) => {
            'productName': product.name,
            'quantity': 1,
            'unit': '',
            'notes': '',
          },
        ),
      ];

      final updatedList = list.copyWith(
        items: updatedItems,
        itemDetails: updatedItemDetails,
        totalProducts: updatedItems.length,
        updatedAt: DateTime.now(),
      );

      final previous = state;
      final currentLists = state is AsyncData<List<ShoppingListModel>>
          ? (state as AsyncData<List<ShoppingListModel>>).value
          : const <ShoppingListModel>[];
      state = AsyncValue.data(currentLists.map((item) => item.id == list.id ? updatedList : item).toList());
      try {
        await _repository.updateList(updatedList);
      } catch (_) {
        state = previous;
        rethrow;
      }
    } catch (e, stackTrace) {
      debugPrint('================================');
      debugPrint('SHOPPING LIST APPEND ERROR');
      debugPrint(e.toString());
      debugPrint(stackTrace.toString());
      debugPrint('================================');

      rethrow;
    }
  }

  Future<void> deleteList(String id) async {
    final previous = state;
    final currentLists = state is AsyncData<List<ShoppingListModel>>
        ? (state as AsyncData<List<ShoppingListModel>>).value
        : const <ShoppingListModel>[];
    state = AsyncValue.data(currentLists.where((item) => item.id != id).toList());

    try {
      await _repository.deleteList(id);
    } catch (e, stackTrace) {
      debugPrint('================================');
      debugPrint('SHOPPING LIST DELETE ERROR');
      debugPrint(e.toString());
      debugPrint(stackTrace.toString());
      debugPrint('================================');

      state = previous;
      rethrow;
    }
  }
}

final shoppingListProvider =
    AsyncNotifierProvider<ShoppingListProvider, List<ShoppingListModel>>(
        ShoppingListProvider.new);