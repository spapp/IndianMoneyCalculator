import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indian_money_calculator/features/calculators/domain/entities/calculator.dart';
import 'package:indian_money_calculator/features/dashboard/presentation/widgets/calculator_card.dart';
import 'package:indian_money_calculator/features/dashboard/presentation/widgets/calculator_list.dart';
import 'package:indian_money_calculator/features/dashboard/presentation/widgets/quick_access.dart';
import 'package:indian_money_calculator/features/favorites/presentation/favorites_provider.dart';

import '../helpers/pump_app.dart';

const _usage = '{"emi":{"count":3,"last":2000},"gst":{"count":1,"last":3000}}';

void main() {
  final cards = find.byType(CalculatorCard);
  final rows = find.byType(CalculatorRow);

  testWidgets('a new user sees every calculator and no empty shortcuts', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('Indian Money Calculator'), findsOneWidget);
    expect(cards, findsNWidgets(6));
    expect(rows, findsNWidgets(18));
    expect(find.byType(QuickAccess), findsNothing);
  });

  testWidgets('search narrows the list and can be cleared', (tester) async {
    await pumpApp(tester);
    await tester.enterText(find.byType(TextField), 'home loan');
    await tester.pumpAndSettle();
    expect(cards, findsOneWidget);
    expect(rows, findsNothing);

    await tester.enterText(find.byType(TextField), 'crypto');
    await tester.pumpAndSettle();
    expect(find.text('No calculator matches “crypto”'), findsOneWidget);

    await tester.tap(find.text('Clear search'));
    await tester.pumpAndSettle();
    expect(cards, findsNWidgets(6));
  });

  testWidgets('a category shows only its own calculators', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Savings'));
    await tester.pumpAndSettle();
    expect(cards, findsNWidgets(2));
    expect(rows, findsNWidgets(4));

    await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
    await tester.pumpAndSettle();
    expect(cards, findsNWidgets(6));
  });

  testWidgets('starring a calculator adds it to favourites', (tester) async {
    final container = await pumpApp(tester);
    await tester.tap(find.byTooltip('Add EMI to favourites'));
    await tester.pumpAndSettle();
    expect(container.read(favoritesProvider), [CalculatorId.emi]);
    expect(
      find.descendant(of: find.byType(QuickAccess), matching: find.text('EMI')),
      findsOneWidget,
    );
  });

  testWidgets('recent and most used come from saved visits', (tester) async {
    await pumpApp(tester, saved: {'usage': _usage});
    Finder quick(String name) => find.descendant(
      of: find.byType(QuickAccess),
      matching: find.text(name),
    );
    // No favourites yet, so it opens on Recent.
    expect(quick('GST'), findsOneWidget);
    expect(quick('EMI'), findsOneWidget);

    await tester.tap(find.text('Most used'));
    await tester.pumpAndSettle();
    expect(quick('EMI'), findsOneWidget);
    expect(quick('GST'), findsNothing);
  });

  for (final brightness in Brightness.values) {
    testWidgets('meets accessibility guidelines in ${brightness.name} mode', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpApp(tester, saved: {'usage': _usage}, brightness: brightness);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      semantics.dispose();
    });
  }

  for (final (name, size, scale) in [
    ('small phone, double-size text', const Size(320, 568), 2.0),
    ('phone on its side', const Size(844, 390), 1.0),
    ('tablet', const Size(1024, 1366), 1.0),
  ]) {
    // An overflow fails the test by itself.
    testWidgets('fits: $name', (tester) async {
      await pumpApp(
        tester,
        saved: {
          'usage': _usage,
          'favorites': ['fd', 'income-tax'],
        },
        size: size,
        textScale: scale,
      );
      expect(cards, findsNWidgets(6));
    });
  }
}
