import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:namma_stock/models/category.dart';
import 'package:namma_stock/providers/category_provider.dart';

void main() {
  test('addCategory rejects duplicate names and keeps the existing state intact', () async {
    final container = ProviderContainer();
    final notifier = container.read(categoryProvider.notifier);

    notifier.state = [Category.create(name: 'Groceries').copyWith(id: 'existing')];

    expect(
      () async => notifier.addCategory(Category.create(name: 'Groceries')),
      throwsA(isA<StateError>()),
    );
    expect(notifier.state.length, 1);
  });
}
