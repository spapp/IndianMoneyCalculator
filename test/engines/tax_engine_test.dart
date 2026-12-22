import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indian_money_calculator/core/money/invalid_input.dart';
import 'package:indian_money_calculator/core/money/money_math.dart';
import 'package:indian_money_calculator/features/tax/data/bundled_tax_rules.dart';
import 'package:indian_money_calculator/features/tax/domain/investment_deduction.dart';
import 'package:indian_money_calculator/features/tax/domain/salary_engine.dart';
import 'package:indian_money_calculator/features/tax/domain/tax_comparison.dart';
import 'package:indian_money_calculator/features/tax/domain/tax_engine.dart';
import 'package:indian_money_calculator/features/tax/domain/tax_rules.dart';

/// Expected taxes come from a separate Python program using exact fractions.
void main() {
  const rules = BundledTaxRules();
  const engine = TaxEngine();
  final year = rules.byId('2026-27');

  void check(TaxRegime regime, AgeGroup age, Map<int, int> expected) {
    expected.forEach((income, tax) {
      final result = engine.calculate(
        year: year,
        regime: regime,
        taxableIncome: dec('$income'),
        age: age,
      );
      expect(result.total, dec('$tax'), reason: '$regime $age ₹$income');
    });
  }

  test('new regime: slabs, rebate, surcharge and both reliefs', () {
    check(TaxRegime.newRegime, AgeGroup.below60, {
      0: 0,
      400000: 0,
      1200000: 0,
      // Just above ₹12 lakh the tax can't exceed the extra income (+ cess).
      1200010: 10,
      1210000: 10400,
      1270580: 73400,
      1275000: 74100,
      1300000: 78000,
      1500000: 109200,
      2400000: 312000,
      5000000: 1123200,
      5010000: 1133600,
      5500000: 1407120,
      10000000: 2951520,
      10100000: 3055520,
      20100000: 6777680,
      30000000: 11154000,
      60000000: 22854000,
    });
  });

  test('new regime ignores age', () {
    check(TaxRegime.newRegime, AgeGroup.from80, {1500000: 109200});
  });

  test('old regime by age', () {
    check(TaxRegime.oldRegime, AgeGroup.below60, {
      250000: 0,
      500000: 0,
      500010: 13000,
      1000000: 117000,
      1450000: 257400,
      5100000: 1469000,
      50500000: 19776250,
      60000000: 25379250,
    });
    check(TaxRegime.oldRegime, AgeGroup.from60, {
      500000: 0,
      500010: 10400,
      1000000: 114400,
      5100000: 1466400,
      60000000: 25375690,
    });
    check(TaxRegime.oldRegime, AgeGroup.from80, {
      500000: 0,
      1000000: 104000,
      1450000: 244400,
      60000000: 25361440,
    });
  });

  test('a bigger income never leaves you with less in the new regime', () {
    Decimal? before;
    for (var income = 1100000; income <= 5200000; income += 7310) {
      final result = engine.calculate(
        year: year,
        regime: TaxRegime.newRegime,
        taxableIncome: dec('$income'),
      );
      final left = dec('$income') - (result.total - result.cess);
      if (before != null) expect(left >= before - dec('10'), isTrue);
      before = left;
    }
  });

  test('slab lines add up to the income and the slab tax', () {
    final result = engine.calculate(
      year: year,
      regime: TaxRegime.newRegime,
      taxableIncome: dec('2650000'),
    );
    expect(
      result.lines.fold<Decimal>(zero, (sum, line) => sum + line.income),
      dec('2650000'),
    );
    expect(result.slabTax, dec('375000'));
  });

  test('negative income is refused', () {
    expect(
      () => engine.calculate(
        year: year,
        regime: TaxRegime.newRegime,
        taxableIncome: dec('-1'),
      ),
      throwsA(isA<InvalidInput>()),
    );
  });

  group('comparison', () {
    const compare = CompareRegimes();

    test('salary of ₹12.75 lakh is tax-free in the new regime', () {
      final result = compare(
        year,
        TaxProfile(salary: dec('1275000'), otherIncome: zero),
      );
      expect(result.newRegime.tax.total, zero);
      expect(result.newRegime.standardDeduction, dec('75000'));
      expect(result.cheaper, TaxRegime.newRegime);
    });

    test('large deductions can make the old regime cheaper', () {
      final result = compare(
        year,
        TaxProfile(
          salary: dec('1800000'),
          otherIncome: zero,
          hraExemption: dec('400000'),
          investments: dec('150000'),
          homeLoanInterest: dec('200000'),
          extraNps: dec('50000'),
          healthInsurance: dec('50000'),
        ),
      );
      // Taxable ₹9,00,000: 12,500 + 80,000 = 92,500, + 4% = 96,200.
      expect(result.oldRegime.tax.taxableIncome, dec('900000'));
      expect(result.oldRegime.tax.total, dec('96200'));
      expect(result.cheaper, TaxRegime.oldRegime);
      expect(result.saving, dec('54600'));
    });

    test('deductions stop at their limits and at the income', () {
      final result = compare(
        year,
        TaxProfile(
          salary: dec('1000000'),
          otherIncome: zero,
          investments: dec('900000'),
        ),
      );
      expect(result.oldRegime.otherDeductions, dec('150000'));

      final tiny = compare(
        year,
        TaxProfile(
          salary: dec('40000'),
          otherIncome: dec('10000'),
          investments: dec('150000'),
        ),
      );
      expect(tiny.newRegime.standardDeduction, dec('40000'));
      expect(tiny.newRegime.tax.taxableIncome, dec('10000'));
      expect(tiny.oldRegime.tax.taxableIncome, zero);
      expect(tiny.cheaper, isNull);
    });
  });

  test('rent allowance: the least of three amounts', () {
    HraResult hra({String rent = '240000', bool halfSalaryCity = true}) =>
        const SalaryEngine().hra(
          salary: dec('600000'),
          received: dec('300000'),
          rent: dec(rent),
          halfSalaryCity: halfSalaryCity,
        );
    expect(hra().exempt, dec('180000'));
    expect(hra().taxable, dec('120000'));
    expect(hra(rent: '500000').exempt, dec('300000'));
    expect(hra(rent: '500000', halfSalaryCity: false).exempt, dec('240000'));
    expect(hra(rent: '50000').exempt, zero);
  });

  test('the four new 50% cities apply only from 1 April 2026', () {
    expect(year.hraHalfSalaryCities, hasLength(8));
    expect(rules.byId('2025-26').hraHalfSalaryCities, hasLength(4));
  });

  group('take-home pay', () {
    InHandResult pay({
      TaxRegime regime = TaxRegime.newRegime,
      EpfBasis epf = EpfBasis.fullBasic,
      bool gratuity = true,
      String ctc = '1500000',
    }) => const SalaryEngine().inHand(
      year: year,
      epf: currentEpfRules,
      regime: regime,
      ctc: dec(ctc),
      basicPercent: dec('50'),
      epfBasis: epf,
      gratuityInCtc: gratuity,
      professionalTax: dec('2400'),
    );

    test('new regime, provident fund on full basic', () {
      final result = pay();
      expect(result.employerEpf, dec('90000'));
      expect(result.gratuity, dec('36058'));
      expect(result.gross, dec('1373942'));
      expect(result.incomeTax, dec('77830'));
      expect(result.yearly, dec('1203712'));
      expect(result.monthly, dec('100309'));
    });

    test('old regime, provident fund on the ₹25,000 limit', () {
      final result = pay(
        regime: TaxRegime.oldRegime,
        epf: EpfBasis.wageCeiling,
      );
      expect(result.employeeEpf, dec('36000'));
      expect(result.incomeTax, dec('222940'));
      expect(result.yearly, dec('1166602'));
    });

    test('the parts always add up to the cost to company', () {
      final result = pay();
      expect(
        result.yearly +
            result.employeeEpf +
            result.professionalTax +
            result.incomeTax +
            result.employerEpf +
            result.gratuity,
        dec('1500000'),
      );
    });

    test('a package too small for its deductions is refused', () {
      expect(() => pay(ctc: '1000'), throwsA(isA<InvalidInput>()));
    });
  });

  test('investments share one limit', () {
    final result = const AddUpInvestments()({
      'epf': dec('90000'),
      'ppf': dec('100000'),
    }, dec('150000'));
    expect(result.allowed, dec('150000'));
    expect(result.aboveLimit, dec('40000'));
    expect(result.roomLeft, zero);
    expect(result.taxSaved(slabRate: dec('30'), cess: dec('4')), dec('46800'));
  });

  test('every year states its dates, source and complete slabs', () {
    for (final rule in rules.years) {
      expect(rule.from.isBefore(rule.to), isTrue);
      expect(rule.source.isEmpty, isFalse);
      for (final regime in TaxRegime.values) {
        for (final age in AgeGroup.values) {
          final slabs = rule.regimes[regime]!.slabs[age]!;
          expect(slabs.last.upTo, isNull);
          for (var i = 1; i < slabs.length - 1; i++) {
            expect(slabs[i].upTo! > slabs[i - 1].upTo!, isTrue);
            expect(slabs[i].rate > slabs[i - 1].rate, isTrue);
          }
        }
      }
    }
  });
}
