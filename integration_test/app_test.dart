// Runs the real app, with its real database, on a phone or simulator:
//   flutter test integration_test -d <device>
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indian_money_calculator/app.dart';
import 'package:indian_money_calculator/core/storage/preferences_provider.dart';
import 'package:indian_money_calculator/main.dart' as app;
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> start(WidgetTester tester) async {
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [preferencesProvider.overrideWithValue(preferences)],
        child: const IndianMoneyCalculatorApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// A real keyboard moves the page after the text has settled. Put it away
  /// and wait before tapping anything.
  Future<void> type(WidgetTester tester, Finder box, String text) async {
    await tester.enterText(box, text);
    await tester.pumpAndSettle();
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  }

  testWidgets('search, calculate, save, restart and reopen, all offline', (
    tester,
  ) async {
    await start(tester);
    await type(tester, find.byType(TextField), 'home loan');
    await tester.tap(find.text('Home, car and personal loans'));
    await tester.pumpAndSettle();
    expect(find.text('₹43,391'), findsWidgets);

    await type(tester, find.byKey(const ValueKey('input-amount')), '1000000');
    expect(find.text('₹8,678'), findsWidgets);

    final name = 'Test loan ${DateTime.now().millisecondsSinceEpoch}';
    await tester.ensureVisible(find.text('Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    await type(tester, find.widgetWithText(TextField, 'Name'), name);
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    await start(tester);
    await tester.tap(find.byTooltip('History'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(name));
    await tester.pumpAndSettle();
    expect(find.text('10,00,000'), findsOneWidget);
    expect(find.text('₹8,678'), findsWidgets);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete $name'));
    await tester.pumpAndSettle();
    expect(find.text(name), findsNothing);
  });

  testWidgets('calculators of each kind open on this device', (tester) async {
    await start(tester);
    for (final summary in const [
      'Add GST or take it out of a price',
      'Old and new regime, side by side',
      'Yearly return on dated investments',
      'Interest that earns interest',
    ]) {
      final row = find.text(summary);
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(find.text('No result yet'), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
  });

  testWidgets('starts the way it does for a person, ads included', (
    tester,
  ) async {
    await app.main();
    // Not pumpAndSettle: an ad may keep drawing.
    for (var second = 0; second < 8; second++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.text('Indian Money Calculator'), findsOneWidget);
    expect(find.text('EMI'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
