import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:namma_stock/models/category.dart';
import 'package:namma_stock/models/product.dart';
import 'package:namma_stock/providers/category_provider.dart';
import 'package:namma_stock/screens/vendors/category_detail_screen.dart';
import 'package:namma_stock/screens/vendors/vendors_list_screen.dart';

void main() {
  testWidgets('vendors list empty state shows the existing floating action button', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: VendorsListScreen()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text("You haven't created any category yet."), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });

  testWidgets('category detail screen renders the product row controls', (tester) async {
    final container = ProviderContainer();
    container.read(categoryProvider.notifier).state = [
      Category.create(name: 'Groceries', products: [Product.create(name: 'milk')]).copyWith(id: 'dummy'),
    ];

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: CategoryDetailScreen(categoryId: 'dummy')),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('milk'), findsOneWidget);
    expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
    expect(find.byIcon(Icons.delete_outline_rounded), findsOneWidget);
    expect(find.byIcon(Icons.drag_handle_rounded), findsOneWidget);
  });
}
