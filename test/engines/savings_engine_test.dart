import 'package:flutter_test/flutter_test.dart';
import 'package:indian_money_calculator/core/money/interest.dart';
import 'package:indian_money_calculator/core/money/invalid_input.dart';
import 'package:indian_money_calculator/core/money/money_math.dart';
import 'package:indian_money_calculator/features/savings/data/bundled_scheme_rules.dart';
import 'package:indian_money_calculator/features/savings/domain/deposit_engine.dart';
import 'package:indian_money_calculator/features/savings/domain/scheme_engine.dart';
import 'package:indian_money_calculator/features/savings/domain/scheme_rules.dart';

void main() {
  const deposits = DepositEngine();
  const schemes = SchemeEngine();
  const rules = BundledSchemeRules();

  group('fixed deposit', () {
    DepositResult fixed(
      String rate,
      int months, [
      Compounding compounding = Compounding.quarterly,
    ]) => deposits.fixed(
      amount: dec('100000'),
      annualRate: dec(rate),
      months: months,
      compounding: compounding,
    );

    test('whole quarters compound', () {
      final result = fixed('7', 60);
      expect(result.maturity, dec('141477.82'));
      expect(result.interest, dec('41477.82'));
      expect(result.effectiveRate.round(scale: 4), dec('7.1859'));
      expect(result.points, hasLength(5));
    });

    test('months after the last whole quarter earn simple interest', () {
      expect(fixed('6.5', 16).maturity, dec('108980.52'));
      expect(fixed('6', 2).maturity, dec('101000'));
    });

    test('no interest, and other compounding', () {
      expect(fixed('0', 24).maturity, dec('100000'));
      expect(fixed('10', 12, Compounding.yearly).maturity, dec('110000'));
      expect(fixed('12', 2, Compounding.monthly).maturity, dec('102010'));
    });
  });

  test('recurring deposit', () {
    DepositResult recurring(String monthly, String rate, int months) =>
        deposits.recurring(
          monthly: dec(monthly),
          annualRate: dec(rate),
          months: months,
        );
    // ₹100 a month in a five-year post office RD at 6.7%.
    expect(recurring('100', '6.7', 60).maturity, dec('7136.58'));
    expect(recurring('5000', '7', 13).maturity, dec('67701.04'));
    expect(recurring('5000', '0', 12).interest, zero);
    expect(() => recurring('5000', '7', 2), throwsA(isA<InvalidInput>()));
  });

  group('PPF', () {
    final ppf = rules.rulesFor(Scheme.ppf);
    SchemeResult save(
      String perYear, {
      DepositTiming timing = DepositTiming.onceAYear,
      int extraYears = 0,
    }) => schemes.yearlyScheme(
      rules: ppf,
      perYear: dec(perYear),
      annualRate: ppf.annualRate,
      timing: timing,
      extraYears: extraYears,
    );

    test('₹1.5 lakh every April for 15 years', () {
      final result = save('150000');
      expect(result.deposited, dec('2250000'));
      expect(result.maturity.round(), dec('4068209'));
      expect(result.points, hasLength(15));
      expect(result.points.first.value, dec('160650'));
    });

    test('monthly deposits earn less than one in April', () {
      final result = save('150000', timing: DepositTiming.everyMonth);
      expect(result.deposited, dec('2250000'));
      expect(result.maturity.round(), dec('3944599'));
    });

    test('a five-year extension', () {
      final result = save('150000', extraYears: 5);
      expect(result.points, hasLength(20));
      expect(result.maturity.round(), dec('6658288'));
    });

    test('yearly limits', () {
      expect(save('500').deposited, dec('7500'));
      expect(() => save('499'), throwsA(isA<InvalidInput>()));
      expect(() => save('150000.01'), throwsA(isA<InvalidInput>()));
    });
  });

  test('Sukanya: 15 years of deposits, 21 years of interest', () {
    final sukanya = rules.rulesFor(Scheme.sukanya);
    final result = schemes.yearlyScheme(
      rules: sukanya,
      perYear: dec('150000'),
      annualRate: sukanya.annualRate,
      timing: DepositTiming.onceAYear,
    );
    expect(result.deposited, dec('2250000'));
    expect(result.maturity.round(), dec('7182119'));
    expect(result.points, hasLength(21));
  });

  test('National Savings Certificate', () {
    final nsc = rules.rulesFor(Scheme.nsc);
    final result = schemes.certificate(
      rules: nsc,
      amount: dec('10000'),
      annualRate: nsc.annualRate,
    );
    expect(result.maturity, dec('14490.34'));
  });

  test('Senior Citizens’ Savings Scheme', () {
    final scss = rules.rulesFor(Scheme.scss);
    PayoutResult pay(String amount) => schemes.quarterlyPayout(
      rules: scss,
      amount: dec(amount),
      annualRate: scss.annualRate,
    );
    expect(pay('100000').perQuarter, dec('2050'));
    expect(pay('3000000').perQuarter, dec('61500'));
    expect(pay('3000000').total, dec('1230000'));
    expect(() => pay('3000001'), throwsA(isA<InvalidInput>()));
  });

  test('every scheme rate carries its dates and source', () {
    for (final scheme in Scheme.values) {
      final rule = rules.rulesFor(scheme);
      expect(rule.scheme, scheme);
      expect(rule.rateFrom.isBefore(rule.rateTo), isTrue);
      expect(rule.source.isEmpty, isFalse);
      expect(rule.coversDate(DateTime(2026, 12, 31, 23)), isTrue);
      expect(rule.coversDate(DateTime(2027)), isFalse);
    }
  });
}
