import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indian_money_calculator/features/calculators/domain/entities/calculator.dart';
import 'package:indian_money_calculator/features/history/data/sqlite_history_repository.dart';
import 'package:indian_money_calculator/features/history/domain/saved_calculation.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../helpers/fakes.dart';
import '../helpers/pump_app.dart';

SavedCalculation _entry(int minute, {String? name, String amount = '1000'}) =>
    SavedCalculation(
      calculator: CalculatorId.gst,
      values: {'amount': amount, 'slab': '18'},
      resultLabel: 'Price with GST',
      resultValue: '₹1,180',
      updatedAt: DateTime(2026, 12, 22, 9, minute),
      name: name,
    );

void main() {
  group('database', () {
    late SqliteHistoryRepository repository;

    setUp(() {
      sqfliteFfiInit();
      repository = SqliteHistoryRepository(
        factory: databaseFactoryFfi,
        path: inMemoryDatabasePath,
      );
    });
    tearDown(() => repository.close());

    test('keeps what was entered, newest first', () async {
      await repository.put(_entry(1));
      final id = await repository.put(_entry(2, name: 'Fridge “new” ₹'));
      final loaded = await repository.load();
      expect(loaded.map((e) => e.name), ['Fridge “new” ₹', null]);
      expect(loaded.first.id, id);
      expect(loaded.first.values, {'amount': '1000', 'slab': '18'});
      expect(loaded.first.calculator, CalculatorId.gst);
      expect(loaded.first.updatedAt, DateTime(2026, 12, 22, 9, 2));
    });

    test('the same id is replaced, not added again', () async {
      final id = await repository.put(_entry(1));
      await repository.put(_entry(2, amount: '50').copyWith(id: id));
      expect((await repository.load()).single.values['amount'], '50');
    });

    test(
      'trimming drops the oldest unnamed ones and never a saved one',
      () async {
        await repository.put(_entry(0, name: 'Kept'));
        for (var minute = 1; minute <= 5; minute++) {
          await repository.put(_entry(minute));
        }
        await repository.trimHistory(keep: 2);
        expect((await repository.load()).map((e) => e.updatedAt.minute), [
          5,
          4,
          0,
        ]);
        await repository.trimHistory(keep: 0);
        expect((await repository.load()).single.name, 'Kept');
        await repository.delete((await repository.load()).single.id!);
        expect(await repository.load(), isEmpty);
      },
    );
  });

  group('screen', () {
    final amount = find.byKey(const ValueKey('input-amount'));

    testWidgets('a pause stores one entry, and more changes update it', (
      tester,
    ) async {
      final history = MemoryHistory();
      final container = await pumpApp(tester, history: history);
      container.go('/calculator/gst');
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 5));
      expect(history.entries, isEmpty, reason: 'nothing was entered');

      for (final typed in ['2000', '3000']) {
        await tester.enterText(amount, typed);
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();
      }
      expect(history.entries.values.single.resultValue, '₹3,540');
    });

    testWidgets('leaving straight away still stores it', (tester) async {
      final history = MemoryHistory();
      final container = await pumpApp(tester, history: history);
      container.go('/calculator/gst');
      await tester.pumpAndSettle();
      await tester.enterText(amount, '2000');
      await tester.pump();
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(history.entries.values.single.resultValue, '₹2,360');
    });

    testWidgets('an entry opens with its own inputs', (tester) async {
      final history = MemoryHistory([_entry(1, amount: '4500')]);
      await pumpApp(tester, history: history);
      await tester.tap(find.byTooltip('History'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('GST'));
      await tester.pumpAndSettle();
      expect(find.text('4,500'), findsOneWidget);
      expect(find.text('₹5,310'), findsWidgets);
    });

    testWidgets('saving with a name, then filtering and deleting', (
      tester,
    ) async {
      final history = MemoryHistory();
      final container = await pumpApp(tester, history: history);
      container.go('/calculator/gst');
      await tester.pumpAndSettle();
      final save = find.text('Save');
      await tester.ensureVisible(save);
      await tester.pumpAndSettle();
      await tester.tap(save);
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, 'Name'), 'Fridge');
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();
      expect(find.text('Saved as “Fridge”'), findsOneWidget);
      expect(history.entries.values.single.name, 'Fridge');

      container.go('/history');
      await tester.pumpAndSettle(const Duration(seconds: 5));
      await tester.tap(find.widgetWithText(ChoiceChip, 'Saved'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Delete Fridge'));
      await tester.pumpAndSettle();
      expect(history.entries, isEmpty);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(history.entries.values.single.name, 'Fridge');
    });

    testWidgets('calculators work when the database doesn’t', (tester) async {
      final history = MemoryHistory()..isBroken = true;
      final container = await pumpApp(tester, history: history);
      container.go('/calculator/gst');
      await tester.pumpAndSettle();
      await tester.enterText(amount, '2000');
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text('₹2,360'), findsWidgets);
      container.go('/history');
      await tester.pumpAndSettle();
      expect(find.textContaining('can’t be opened'), findsOneWidget);
    });

    testWidgets('fits a small phone with double-size text', (tester) async {
      final container = await pumpApp(
        tester,
        history: MemoryHistory([
          _entry(1),
          _entry(2, name: 'A long name ' * 4),
        ]),
        size: const Size(320, 568),
        textScale: 2,
      );
      container.go('/history');
      await tester.pumpAndSettle();
      expect(find.byType(ListTile), findsNWidgets(2));
    });
  });
}
