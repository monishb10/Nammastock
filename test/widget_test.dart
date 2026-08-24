// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:namma_stock/app.dart';
import 'package:namma_stock/core/constants/app_strings.dart';

void main() {
  testWidgets('Namma Stock app boots to the login screen', (tester) async {
    await tester.pumpWidget(const NammaStockApp());

    expect(find.text(AppStrings.welcomeBack), findsOneWidget);
  });
}
