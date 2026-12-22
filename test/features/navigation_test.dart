import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indian_money_calculator/features/ads/presentation/ad_slot.dart';
import 'package:indian_money_calculator/features/calculators/presentation/calculator_providers.dart';
import 'package:indian_money_calculator/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:indian_money_calculator/features/usage/presentation/usage_provider.dart';

import '../helpers/pump_app.dart';

void main() {
  testWidgets('every card opens its calculator and Back returns', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    for (final calculator in container.read(calculatorsProvider)) {
      final summary = find.text(calculator.summary);
      await tester.ensureVisible(summary);
      await tester.pumpAndSettle();
      await tester.tap(summary);
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, calculator.name), findsOneWidget);
      expect(find.text('No result yet'), findsNothing);
      expect(find.byType(AdSlot), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(DashboardScreen), findsOneWidget);
    }
    expect(container.read(usageProvider), hasLength(24));
  });

  testWidgets('a link to an unknown page offers a way back', (tester) async {
    final container = await pumpApp(tester);
    for (final link in ['/calculator/lottery', '/nowhere']) {
      container.go(link);
      await tester.pumpAndSettle();
      expect(find.text('That page isn’t in the app'), findsOneWidget);
      await tester.tap(find.text('See all calculators'));
      await tester.pumpAndSettle();
      expect(find.byType(DashboardScreen), findsOneWidget);
    }
    expect(container.read(usageProvider), isEmpty);
  });
}
