import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indian_money_calculator/features/calculators/domain/entities/calculator.dart';
import 'package:indian_money_calculator/features/calculators/presentation/widgets/result_bar.dart';

import '../helpers/fakes.dart';
import '../helpers/pump_app.dart';

void main() {
  Finder box(String key) => find.byKey(ValueKey('input-$key'));
  Finder answer(String text) =>
      find.descendant(of: find.byType(ResultBar), matching: find.text(text));

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('the answer changes with every key', (tester) async {
    final container = await pumpApp(tester);
    container.go('/calculator/emi');
    await tester.pumpAndSettle();
    expect(answer('₹43,391'), findsOneWidget);

    await tester.enterText(box('amount'), '1000000');
    await tester.pumpAndSettle();
    expect(find.text('10,00,000'), findsOneWidget);
    expect(answer('₹8,678'), findsOneWidget);
    await letHistorySave(tester);
  });

  testWidgets('a choice fills in its example and updates the boxes', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    container.go('/calculator/emi');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Car'));
    expect(find.text('8,00,000'), findsOneWidget);
    expect(find.text('9.5'), findsOneWidget);
    await letHistorySave(tester);
  });

  testWidgets('the slider changes the box and the answer', (tester) async {
    final container = await pumpApp(tester);
    container.go('/calculator/sip');
    await tester.pumpAndSettle();
    final slider = find.byType(Slider).first;
    await tester.drag(slider, const Offset(80, 0));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(box('monthly')).controller!.text,
      isNot('10,000'),
    );
    await letHistorySave(tester);
  });

  testWidgets('a bad value says what to do and hides the old answer', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    container.go('/calculator/emi');
    await tester.pumpAndSettle();
    await tester.enterText(box('amount'), '5');
    await tester.pumpAndSettle();
    expect(find.text('Enter ₹1,000 or more'), findsOneWidget);
    expect(answer('Fix the highlighted box'), findsOneWidget);
    expect(find.text('Share'), findsNothing);

    await tap(tester, find.byTooltip('Reset'));
    expect(answer('₹43,391'), findsOneWidget);
    expect(find.text('50,00,000'), findsOneWidget);
  });

  testWidgets('a term of nothing is explained on the years box', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    container.go('/calculator/fd');
    await tester.pumpAndSettle();
    await tester.enterText(box('years'), '');
    await tester.pumpAndSettle();
    expect(find.text('Choose between 1 and 240 months'), findsOneWidget);
    await letHistorySave(tester);
  });

  testWidgets('deduction boxes appear only when asked for', (tester) async {
    final container = await pumpApp(tester);
    container.go('/calculator/income-tax');
    await tester.pumpAndSettle();
    expect(box('investments'), findsNothing);
    await tap(tester, find.byKey(const ValueKey('deductions-yes')));
    expect(box('investments'), findsOneWidget);
    await letHistorySave(tester);
  });

  testWidgets('XIRR amounts can be added, changed and removed', (tester) async {
    final container = await pumpApp(tester);
    container.go('/calculator/xirr');
    await tester.pumpAndSettle();
    expect(find.byTooltip('Remove amount 3'), findsOneWidget);
    await tap(tester, find.text('Add an amount'));
    expect(find.byTooltip('Remove amount 4'), findsOneWidget);
    await tap(tester, find.byTooltip('Remove amount 4'));
    expect(find.byTooltip('Remove amount 4'), findsNothing);

    // Clearing and retyping a received amount must not turn it into money in.
    final third = find.widgetWithText(TextField, 'Amount 3');
    await tester.ensureVisible(third);
    await tester.enterText(third, '');
    await tester.pumpAndSettle();
    await tester.enterText(third, '110000');
    await tester.pumpAndSettle();
    expect(find.text('No result yet'), findsNothing);
    await letHistorySave(tester);
  });

  testWidgets('the payment schedule opens to years, then months', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    container.go('/calculator/emi');
    await tester.pumpAndSettle();
    expect(find.text('Year 1'), findsNothing);
    await tap(tester, find.text('Payment schedule'));
    expect(find.text('Year 20'), findsOneWidget);
    await tap(tester, find.text('Year 1'));
    expect(find.text('Month 12'), findsOneWidget);
  });

  testWidgets('share, PDF and print send the same result', (tester) async {
    final sharer = FakeSharer();
    final container = await pumpApp(tester, sharer: sharer);
    container.go('/calculator/gst');
    await tester.pumpAndSettle();
    for (final button in ['Share', 'PDF', 'Print']) {
      await tap(tester, find.text(button));
    }
    expect(
      [for (final (kind, _) in sharer.shared) kind],
      ['text', 'pdf', 'print'],
    );
    final report = sharer.shared.first.$2;
    expect(report.title, 'GST calculation');
    expect(report.report.headline.value, '₹1,180');
    expect(report.inputs.map((input) => input.value), contains('₹1,000'));

    sharer.isBroken = true;
    await tap(tester, find.text('Share'));
    expect(find.textContaining('That didn’t work'), findsOneWidget);
  });

  testWidgets('old rules say so', (tester) async {
    final container = await pumpApp(tester, now: DateTime(2027, 2));
    container.go('/calculator/ppf');
    await tester.pumpAndSettle();
    expect(
      find.textContaining('may have announced a new rate'),
      findsOneWidget,
    );
  });

  for (final size in const [Size(852, 393), Size(667, 375)]) {
    testWidgets('sideways with the keyboard up: ${size.width}', (tester) async {
      final container = await pumpApp(tester, size: size);
      container.go('/calculator/emi');
      await tester.pumpAndSettle();
      await tap(tester, find.text('Save'));
      tester.view.viewInsets = const FakeViewPadding(bottom: 230);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final name = find.widgetWithText(TextField, 'Name');
      expect(tester.getSize(name).height, greaterThan(50));

      await tester.enterText(name, 'Flat');
      await tap(tester, find.widgetWithText(FilledButton, 'Save'));
      expect(find.text('Saved as “Flat”'), findsOneWidget);
      // The keyboard stays up while an amount is typed.
      await tester.enterText(box('amount'), '1000000');
      await tester.pumpAndSettle();
      expect(answer('₹8,678'), findsOneWidget);
      await letHistorySave(tester);
    });
  }

  group('every calculator', () {
    for (final id in CalculatorId.values) {
      testWidgets('${id.slug} fits and is accessible', (tester) async {
        final semantics = tester.ensureSemantics();
        for (final (size, scale, brightness) in [
          (const Size(320, 568), 2.0, Brightness.light),
          (const Size(390, 844), 1.0, Brightness.dark),
          (const Size(667, 375), 1.0, Brightness.light),
          (const Size(1180, 820), 1.0, Brightness.light),
        ]) {
          final container = await pumpApp(
            tester,
            size: size,
            textScale: scale,
            brightness: brightness,
          );
          container.go('/calculator/${id.slug}');
          await tester.pumpAndSettle();
          expect(find.byType(ResultBar), findsOneWidget);
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          // On the smallest screen boxes sit half under the answer, where the
          // contrast of a hidden part means nothing.
          if (scale == 1) {
            await expectLater(tester, meetsGuideline(textContrastGuideline));
          }
          await tester.pumpWidget(const SizedBox());
        }
        semantics.dispose();
      });
    }
  });
}
