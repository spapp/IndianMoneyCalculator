import 'package:flutter_test/flutter_test.dart';
import 'package:indian_money_calculator/features/calculators/domain/entities/calculator.dart';
import 'package:indian_money_calculator/features/usage/data/preferences_usage_repository.dart';
import 'package:indian_money_calculator/features/usage/domain/entities/calculator_usage.dart';
import 'package:indian_money_calculator/features/usage/domain/usecases/rank_usage.dart';
import 'package:indian_money_calculator/features/usage/domain/usecases/record_open.dart';
import 'package:shared_preferences/shared_preferences.dart';

DateTime _minute(int minute) => DateTime(2026, 12, 22, 10, minute);

void main() {
  List<CalculatorUsage> open(List<CalculatorId> ids) {
    var usage = const <CalculatorUsage>[];
    for (final (minute, id) in ids.indexed) {
      usage = const RecordOpen()(usage, id, _minute(minute));
    }
    return usage;
  }

  test('opening again raises the count and moves the time', () {
    final usage = open([CalculatorId.emi, CalculatorId.gst, CalculatorId.emi]);
    final emi = usage.singleWhere((entry) => entry.id == CalculatorId.emi);
    expect(emi.openCount, 2);
    expect(emi.lastOpened, _minute(2));
  });

  test('recent is newest first and stops at the limit', () {
    final recent = const RankUsage().recent(open(CalculatorId.values));
    expect(recent, CalculatorId.values.reversed.take(RankUsage.limit));
  });

  test('most used ignores single visits; ties go to the newest', () {
    final usage = open([
      CalculatorId.emi,
      CalculatorId.emi,
      CalculatorId.emi,
      CalculatorId.sip,
      CalculatorId.sip,
      CalculatorId.gst,
      CalculatorId.gst,
      CalculatorId.ppf,
    ]);
    expect(const RankUsage().mostUsed(usage), [
      CalculatorId.emi,
      CalculatorId.gst,
      CalculatorId.sip,
    ]);
  });

  group('storage', () {
    Future<PreferencesUsageRepository> repository([String? saved]) async {
      SharedPreferences.setMockInitialValues({
        PreferencesUsageRepository.key: ?saved,
      });
      return PreferencesUsageRepository(await SharedPreferences.getInstance());
    }

    test('saves, loads and clears', () async {
      final storage = await repository();
      await storage.save(open([CalculatorId.emi, CalculatorId.emi]));
      final entry = storage.load().single;
      expect(entry.id, CalculatorId.emi);
      expect(entry.openCount, 2);
      expect(entry.lastOpened, _minute(1));

      await storage.clear();
      expect(storage.load(), isEmpty);
    });

    test('damaged data never stops the app opening', () async {
      for (final damaged in ['', 'not json', '[]', '{"emi": 3}', 'null']) {
        expect((await repository(damaged)).load(), isEmpty, reason: damaged);
      }
      final partly = await repository(
        '{"emi": {"count": "x"}, "gst": {"count": 1, "last": 0}}',
      );
      expect(partly.load().single.id, CalculatorId.gst);
    });
  });
}
