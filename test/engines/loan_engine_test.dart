import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indian_money_calculator/core/money/invalid_input.dart';
import 'package:indian_money_calculator/core/money/money_math.dart';
import 'package:indian_money_calculator/features/loans/domain/loan.dart';
import 'package:indian_money_calculator/features/loans/domain/loan_engine.dart';

LoanTerms _loan(String amount, String rate, int months) =>
    LoanTerms(principal: dec(amount), annualRate: dec(rate), months: months);

/// Expected values come from a separate Python program (60-digit decimals).
void main() {
  const engine = LoanEngine();
  final home = _loan('5000000', '8.5', 240);

  test('EMI', () {
    for (final (amount, rate, months, emi) in [
      ('5000000', '8.5', 240, '43391.16'),
      ('1000000', '9', 60, '20758.36'),
      ('3000000', '7.35', 360, '20669.16'),
      ('100000', '24', 12, '9455.96'),
    ]) {
      expect(engine.emi(_loan(amount, rate, months)), dec(emi));
    }
  });

  test('no interest means the amount divided by the months', () {
    final schedule = engine.schedule(_loan('100000', '0', 7));
    expect(schedule.emi, dec('14285.71'));
    expect(schedule.totalInterest, zero);
    expect(schedule.instalments.last.payment, dec('14285.74'));
  });

  test('one month', () {
    final schedule = engine.schedule(_loan('12000', '12', 1));
    expect(schedule.months, 1);
    expect(schedule.totalInterest, dec('120'));
    expect(schedule.totalPaid, dec('12120'));
  });

  test('the schedule clears the loan to the paisa', () {
    for (final loan in [
      home,
      _loan('10000', '30', 360),
      _loan('1', '10', 12),
      _loan('99999999.99', '13.37', 479),
    ]) {
      final schedule = engine.schedule(loan);
      expect(schedule.months, lessThanOrEqualTo(loan.months));
      expect(schedule.instalments.last.balance, zero);
      expect(
        schedule.instalments.fold<Decimal>(
          zero,
          (sum, row) => sum + row.principal,
        ),
        loan.principal,
      );
      expect(
        schedule.instalments.fold<Decimal>(
          zero,
          (sum, row) => sum + row.payment,
        ),
        schedule.totalPaid,
      );
    }
    final schedule = engine.schedule(home);
    expect(schedule.months, 240);
    expect(schedule.totalInterest, dec('5413879.44'));
    expect(schedule.instalments.first.interest, dec('35416.67'));
    expect(schedule.instalments.last.payment, dec('43392.20'));
  });

  group('prepayment', () {
    Prepayment extra({
      String lump = '0',
      int month = 12,
      String monthly = '0',
      PrepaymentEffect effect = PrepaymentEffect.finishSooner,
    }) => Prepayment(
      lumpSum: dec(lump),
      lumpSumMonth: month,
      monthly: dec(monthly),
      effect: effect,
    );

    test('a lump sum with the same EMI finishes sooner', () {
      final result = engine.withPrepayment(home, extra(lump: '500000'));
      expect(result.months, 192);
      expect(result.totalInterest, dec('3810188.54'));
      expect(result.finalEmi, result.emi);
    });

    test('a lump sum can lower the EMI instead', () {
      final result = engine.withPrepayment(
        home,
        extra(lump: '500000', effect: PrepaymentEffect.lowerEmi),
      );
      expect(result.months, 240);
      expect(result.finalEmi, dec('38963.93'));
      expect(result.totalInterest, dec('4904472.16'));
    });

    test('a little extra every month', () {
      final result = engine.withPrepayment(home, extra(monthly: '5000'));
      expect(result.months, 187);
      expect(result.totalInterest, dec('4024629.31'));
    });

    test('paying more than is owed just closes the loan', () {
      final result = engine.withPrepayment(
        _loan('100000', '10', 12),
        extra(lump: '100000', month: 6),
      );
      expect(result.months, 6);
      expect(result.instalments.last.balance, zero);
    });
  });

  test('inputs that make no sense are refused', () {
    for (final (loan, field) in [
      (_loan('0', '8', 12), 'amount'),
      (_loan('-5', '8', 12), 'amount'),
      (_loan('1000', '-1', 12), 'rate'),
      (_loan('1000', '60.1', 12), 'rate'),
      (_loan('1000', '8', 0), 'years'),
      (_loan('1000', '8', 481), 'years'),
    ]) {
      expect(
        () => engine.emi(loan),
        throwsA(isA<InvalidInput>().having((e) => e.field, 'field', field)),
      );
    }
    expect(
      () => engine.withPrepayment(
        home,
        Prepayment(lumpSum: one, lumpSumMonth: 241, monthly: zero),
      ),
      throwsA(isA<InvalidInput>()),
    );
  });
}
