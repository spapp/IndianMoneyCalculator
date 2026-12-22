import 'package:flutter_test/flutter_test.dart';
import 'package:indian_money_calculator/core/money/invalid_input.dart';
import 'package:indian_money_calculator/core/money/money_math.dart';
import 'package:indian_money_calculator/features/investments/domain/investment_engine.dart';
import 'package:indian_money_calculator/features/investments/domain/return_rates.dart';

void main() {
  const engine = InvestmentEngine();
  const rates = ReturnRates();

  test('SIP matches the closed formula', () {
    for (final (monthly, rate, years, value) in [
      ('5000', '12', 10, '1161695.38'),
      ('10000', '15', 20, '15159549.75'),
    ]) {
      final result = engine.sip(
        monthly: dec(monthly),
        annualReturn: dec(rate),
        years: years,
      );
      expect(result.value, dec(value));
      expect(result.points, hasLength(years));
    }
  });

  test('SIP with no growth returns what was put in', () {
    final result = engine.sip(
      monthly: dec('1000'),
      annualReturn: zero,
      years: 2,
    );
    expect(result.value, dec('24000'));
    expect(result.returns, zero);
  });

  test('step-up raises the instalment every year', () {
    final result = engine.sip(
      monthly: dec('10000'),
      annualReturn: dec('12'),
      years: 3,
      stepUp: dec('10'),
    );
    expect(result.invested, dec('397200'));
    expect(result.value, dec('476409.93'));
    final flat = engine.sip(
      monthly: dec('10000'),
      annualReturn: dec('12'),
      years: 3,
      stepUp: zero,
    );
    expect(flat.invested, dec('360000'));
  });

  test('lumpsum', () {
    final result = engine.lumpsum(
      amount: dec('100000'),
      annualReturn: dec('12'),
      years: 10,
    );
    expect(result.value, dec('310584.82'));
    expect(result.returns, dec('210584.82'));
  });

  test('inflation', () {
    expect(engine.futureCost(dec('100000'), dec('6'), 20), dec('320713.55'));
    expect(
      engine.futureBuyingPower(dec('100000'), dec('6'), 20),
      dec('31180.47'),
    );
  });

  group('goal', () {
    GoalResult goal(String savings) => engine.goal(
      targetToday: dec('1000000'),
      inflation: dec('6'),
      annualReturn: dec('12'),
      years: 10,
      savings: dec(savings),
    );

    test('finds the SIP or single amount, rounded up', () {
      final result = goal('100000');
      expect(result.futureTarget, dec('1790847.70'));
      expect(result.savingsWillBe, dec('310584.82'));
      expect(result.monthly, dec('6372'));
      expect(result.oneTime, dec('476606'));
    });

    test('the SIP it suggests does reach the goal', () {
      final result = goal('0');
      final sip = engine.sip(
        monthly: result.monthly,
        annualReturn: dec('12'),
        years: 10,
      );
      expect(sip.value, greaterThan(result.futureTarget));
    });

    test('needs nothing when savings are already enough', () {
      expect(goal('1000000').monthly, zero);
      expect(goal('1000000').oneTime, zero);
    });
  });

  test('CAGR', () {
    double cagr(String start, String end, int months) =>
        rates.cagr(start: dec(start), end: dec(end), months: months);
    expect(cagr('100000', '200000', 60), closeTo(14.8698355, 1e-6));
    expect(cagr('100000', '100000', 60), closeTo(0, 1e-9));
    expect(cagr('100000', '50000', 12), closeTo(-50, 1e-9));
    expect(cagr('100000', '0', 12), closeTo(-100, 1e-9));
    expect(cagr('100000', '110000', 6), closeTo(21, 1e-9));
    expect(() => cagr('0', '5', 12), throwsA(isA<InvalidInput>()));
  });

  group('XIRR', () {
    CashFlow flow(int year, int month, int day, String amount) =>
        CashFlow(DateTime(year, month, day), dec(amount));

    test('matches the worked example in Excel’s documentation', () {
      final flows = [
        flow(2008, 1, 1, '-10000'),
        flow(2008, 3, 1, '2750'),
        flow(2008, 10, 30, '4250'),
        flow(2009, 2, 15, '3250'),
        flow(2009, 4, 1, '2750'),
      ];
      expect(rates.xirr(flows), closeTo(37.33625335, 1e-6));
      expect(
        rates.xirr(flows.reversed.toList()),
        closeTo(37.33625335, 1e-6),
        reason: 'order must not matter',
      );
    });

    test('simple gains, losses and no change over one year', () {
      double year(String back) =>
          rates.xirr([flow(2025, 1, 1, '-1000'), flow(2026, 1, 1, back)]);
      expect(year('1100'), closeTo(10, 1e-6));
      expect(year('800'), closeTo(-20, 1e-6));
      expect(year('1000'), closeTo(0, 1e-6));
    });

    test('refuses flows with no answer', () {
      for (final flows in [
        <CashFlow>[],
        [flow(2025, 1, 1, '-1000')],
        [flow(2025, 1, 1, '-1000'), flow(2026, 1, 1, '-1000')],
        [flow(2025, 1, 1, '-1000'), flow(2025, 1, 1, '1100')],
      ]) {
        expect(() => rates.xirr(flows), throwsA(isA<InvalidInput>()));
      }
    });
  });

  test('inputs that make no sense are refused', () {
    expect(
      () => engine.sip(monthly: zero, annualReturn: dec('12'), years: 5),
      throwsA(isA<InvalidInput>()),
    );
    expect(
      () => engine.sip(monthly: one, annualReturn: dec('-1'), years: 5),
      throwsA(isA<InvalidInput>()),
    );
    expect(
      () => engine.lumpsum(amount: one, annualReturn: dec('12'), years: 51),
      throwsA(isA<InvalidInput>()),
    );
  });
}
