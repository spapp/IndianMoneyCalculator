import 'package:flutter_test/flutter_test.dart';
import 'package:indian_money_calculator/core/money/interest.dart';
import 'package:indian_money_calculator/core/money/invalid_input.dart';
import 'package:indian_money_calculator/core/money/money_math.dart';

void main() {
  test('decimals are exact where floating point is not', () {
    expect(dec('0.1') + dec('0.2'), dec('0.3'));
    expect(percentOf(dec('1.15'), dec('100')), dec('1.15'));
  });

  test('halves round up, away from zero', () {
    expect(Rounding.paise.apply(dec('1.005')), dec('1.01'));
    expect(Rounding.paise.apply(dec('1.004999')), dec('1.00'));
    expect(Rounding.paise.apply(dec('-1.005')), dec('-1.01'));
    expect(Rounding.rupee.apply(dec('2.5')), dec('3'));
    expect(Rounding.tenRupees.apply(dec('12345')), dec('12350'));
    expect(Rounding.tenRupees.apply(dec('12344.99')), dec('12340'));
  });

  test('power and root agree with each other', () {
    expect(power(dec('1.1'), 0), one);
    expect(power(dec('1.1'), 3), dec('1.331'));
    expect(power(zero, 5), zero);
    expect(root(dec('1.331'), 3).round(scale: 20), dec('1.1'));
    expect(root(one, 3), one);
  });

  test('range checks name the field they are about', () {
    checkRange('rate', dec('10'), max: dec('10'));
    checkRange('rate', zero);
    for (final (value, max) in [('-0.01', '10'), ('10.01', '10')]) {
      expect(
        () => checkRange('rate', dec(value), max: dec(max)),
        throwsA(isA<InvalidInput>().having((e) => e.field, 'field', 'rate')),
      );
    }
    expect(() => checkMonths('years', 0), throwsA(isA<InvalidInput>()));
    expect(() => checkMonths('years', 601), throwsA(isA<InvalidInput>()));
  });

  test('simple and compound interest', () {
    expect(simpleInterest(dec('50000'), dec('8'), 18), dec('6000'));
    final value = compoundValue(
      principal: dec('50000'),
      annualRate: dec('8'),
      months: 27,
      compounding: Compounding.halfYearly,
    );
    expect(Rounding.paise.apply(value), dec('59662.79'));
    expect(
      effectiveYearlyRate(dec('8'), Compounding.quarterly).round(scale: 4),
      dec('8.2432'),
    );
    expect(effectiveYearlyRate(dec('8'), Compounding.yearly), dec('8'));
  });

  test('year ends include a short last year', () {
    expect(yearEnds(30).toList(), [12, 24, 30]);
    expect(yearEnds(24).toList(), [12, 24]);
    expect(yearEnds(5).toList(), [5]);
  });
}
