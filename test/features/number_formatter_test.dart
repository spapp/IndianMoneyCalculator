import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indian_money_calculator/features/calculators/presentation/widgets/indian_number_formatter.dart';

void main() {
  const formatter = IndianNumberFormatter();
  TextEditingValue type(String text, [int? cursor]) =>
      formatter.formatEditUpdate(
        TextEditingValue.empty,
        TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: cursor ?? text.length),
        ),
      );

  test('adds Indian commas', () {
    for (final (typed, shown) in [
      ('', ''),
      ('7', '7'),
      ('999', '999'),
      ('1000', '1,000'),
      ('100000', '1,00,000'),
      ('1234567', '12,34,567'),
      ('123456789', '12,34,56,789'),
      ('0012', '12'),
      ('0.5', '0.5'),
      ('1234.', '1,234.'),
      ('1234.56789', '1,234.5678'),
      ('₹ 12,000/-', '12,000'),
      ('1.2.3', '1.23'),
    ]) {
      expect(type(typed).text, shown, reason: typed);
    }
  });

  test('the cursor stays after the digit just typed', () {
    // 12|34567 → 12,|34,567 or 12|,34,567: two digits stay before it.
    final value = type('1234567', 2);
    final before = value.text.substring(0, value.selection.end);
    expect(before.replaceAll(',', ''), '12');
  });

  test('decimals and minus signs only where they make sense', () {
    const whole = IndianNumberFormatter(allowDecimal: false);
    expect(whole.clean('12.5'), '125');
    const signed = IndianNumberFormatter(allowNegative: true);
    expect(signed.clean('-12-5'), '-125');
    expect(IndianNumberFormatter.group('-1234567'), '-12,34,567');
    expect(formatter.clean('-5'), '5');
  });

  test('stops at thirteen digits', () {
    expect(type('1' * 14).text, isEmpty);
  });
}
