import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:namma_stock/models/shopping_list.dart';
import 'package:namma_stock/providers/shopping_list_provider.dart';
import 'package:namma_stock/screens/my_lists/my_lists_screen.dart';

void main() {
  testWidgets('my lists screen shows empty state when no lists exist', (tester) async {
    final container = ProviderContainer(overrides: [
      shoppingListProvider.overrideWith(() => _TestShoppingListNotifier()),
    ]);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: MyListsScreen()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('No Shopping Lists Yet'), findsOneWidget);
  });

  testWidgets('my lists screen shows saved list when lists exist', (tester) async {
    final list = ShoppingListModel.create(
      title: 'Groceries',
      items: ['Milk', 'Eggs'],
      categoryId: 'category-1',
      categoryName: 'Groceries',
      userId: 'test-user',
    );

    final container = ProviderContainer(overrides: [
      shoppingListProvider.overrideWith(() => _TestShoppingListNotifier([list])),
    ]);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: MyListsScreen()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Groceries'), findsOneWidget);
    expect(find.textContaining('products'), findsOneWidget);
  });
}

class _TestShoppingListNotifier extends ShoppingListProvider {
  _TestShoppingListNotifier([this.initialLists = const <ShoppingListModel>[]]);

  final List<ShoppingListModel> initialLists;

  @override
  Future<List<ShoppingListModel>> build() async => initialLists;
}
