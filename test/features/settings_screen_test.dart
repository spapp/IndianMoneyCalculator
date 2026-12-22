import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indian_money_calculator/features/calculators/domain/entities/calculator.dart';
import 'package:indian_money_calculator/features/history/domain/saved_calculation.dart';
import 'package:indian_money_calculator/features/usage/presentation/usage_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fakes.dart';
import '../helpers/pump_app.dart';

void main() {
  Brightness shown(WidgetTester tester) =>
      Theme.of(tester.element(find.byType(Scaffold).last)).brightness;

  testWidgets('choosing Dark applies and is saved', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(shown(tester), Brightness.light);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(shown(tester), Brightness.dark);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('theme'), 'dark');
  });

  testWidgets('a saved theme is used at start', (tester) async {
    await pumpApp(tester, saved: {'theme': 'dark'});
    expect(shown(tester), Brightness.dark);
  });

  testWidgets('clearing activity keeps favourites', (tester) async {
    final container = await pumpApp(
      tester,
      saved: {
        'usage': '{"emi":{"count":2,"last":1}}',
        'favorites': ['gst'],
      },
    );
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear recent and most used'));
    await tester.pumpAndSettle();
    expect(container.read(usageProvider), isEmpty);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('usage'), isNull);
    expect(preferences.getStringList('favorites'), ['gst']);
  });

  testWidgets('clearing history keeps saved calculations', (tester) async {
    SavedCalculation entry(String? name) => SavedCalculation(
      calculator: CalculatorId.gst,
      values: const {},
      resultLabel: 'Price with GST',
      resultValue: '₹1,180',
      updatedAt: DateTime(2026),
      name: name,
    );
    final history = MemoryHistory([entry(null), entry('Fridge')]);
    final container = await pumpApp(tester, history: history);
    container.go('/settings');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear history'));
    await tester.pumpAndSettle();
    expect(history.entries.values.single.name, 'Fridge');
  });

  testWidgets('fits a small phone with double-size text', (tester) async {
    final container = await pumpApp(
      tester,
      size: const Size(320, 568),
      textScale: 2,
    );
    container.go('/settings');
    await tester.pumpAndSettle();
    expect(find.text('Appearance'), findsOneWidget);
  });
}
