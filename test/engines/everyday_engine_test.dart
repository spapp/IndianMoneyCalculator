import 'package:flutter_test/flutter_test.dart';
import 'package:indian_money_calculator/core/money/invalid_input.dart';
import 'package:indian_money_calculator/core/money/money_math.dart';
import 'package:indian_money_calculator/features/everyday/data/bundled_gst_rates.dart';
import 'package:indian_money_calculator/features/everyday/domain/gst.dart';
import 'package:indian_money_calculator/features/everyday/domain/percentages.dart';

void main() {
  group('GST', () {
    GstResult gst(
      String amount,
      String rate, {
      bool included = false,
      bool betweenStates = false,
    }) => const GstEngine().calculate(
      amount: dec(amount),
      rate: dec(rate),
      amountIncludesTax: included,
      betweenStates: betweenStates,
    );

    test('added to a price', () {
      for (final (rate, tax) in [
        ('5', '50'),
        ('12', '120'),
        ('18', '180'),
        ('28', '280'),
        ('40', '400'),
      ]) {
        final result = gst('1000', rate);
        expect(result.gst, dec(tax));
        expect(result.cgst, result.sgst);
        expect(result.total, dec('1000') + dec(tax));
      }
    });

    test('taken out of a price', () {
      final result = gst('1180', '18', included: true);
      expect(result.beforeTax, dec('1000'));
      expect(result.gst, dec('180'));
      final uneven = gst('100', '18', included: true);
      expect(uneven.beforeTax, dec('84.75'));
      expect(uneven.gst, dec('15.25'));
      expect(uneven.cgst + uneven.sgst, dec('15.25'));
    });

    test('taking GST out always adds back to the same total', () {
      for (var paise = 1; paise < 20000; paise += 37) {
        final amount = dec('$paise').shift(-2);
        for (final rate in ['5', '18', '40']) {
          expect(gst('$amount', rate, included: true).total, amount);
        }
      }
    });

    test('between states it is all IGST', () {
      final result = gst('999.99', '18', betweenStates: true);
      expect(result.cgst, zero);
      expect(result.igst, dec('180'));
    });

    test('zero amount, zero rate and bad input', () {
      expect(gst('0', '18').total, zero);
      expect(gst('100', '0', included: true).beforeTax, dec('100'));
      expect(() => gst('-1', '18'), throwsA(isA<InvalidInput>()));
      expect(() => gst('1', '101'), throwsA(isA<InvalidInput>()));
    });

    test('rates know when they applied', () {
      final rates = const BundledGstRates().rates;
      expect(
        [for (final rule in rates.where((r) => r.isCurrent)) rule.rate],
        [dec('5'), dec('18'), dec('40')],
      );
      expect(
        [for (final rule in rates.where((r) => !r.isCurrent)) rule.to],
        [DateTime(2025, 9, 21), DateTime(2025, 9, 21)],
      );
    });
  });

  group('percentages', () {
    const engine = PercentageEngine();

    test('discounts apply one after the other', () {
      final result = engine.discount(
        price: dec('2499'),
        percent: dec('20'),
        extraPercent: dec('10'),
      );
      expect(result.toPay, dec('1799.28'));
      expect(result.saved, dec('699.72'));
      expect(result.effectivePercent, dec('28'));
    });

    test('100% off is free, and a free item has no percentage', () {
      final free = engine.discount(
        price: dec('100'),
        percent: hundred,
        extraPercent: zero,
      );
      expect(free.toPay, zero);
      final nothing = engine.discount(
        price: zero,
        percent: dec('10'),
        extraPercent: zero,
      );
      expect(nothing.effectivePercent, zero);
    });

    test('the three questions', () {
      expect(engine.of(dec('18'), dec('2500')), dec('450'));
      expect(engine.share(dec('45'), dec('60')), dec('75'));
      expect(engine.change(dec('80'), dec('100')), dec('25'));
      expect(engine.change(dec('100'), dec('80')), dec('-20'));
      expect(engine.change(dec('-50'), dec('-25')), dec('50'));
      expect(() => engine.share(one, zero), throwsA(isA<InvalidInput>()));
      expect(() => engine.change(zero, one), throwsA(isA<InvalidInput>()));
    });
  });
}
