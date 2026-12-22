import 'package:flutter/services.dart';

/// Adds Indian commas while typing: 1234567 becomes 12,34,567.
class IndianNumberFormatter extends TextInputFormatter {
  const IndianNumberFormatter({
    this.allowDecimal = true,
    this.allowNegative = false,
  });

  final bool allowDecimal;
  final bool allowNegative;

  static const _maxWholeDigits = 13;
  static const _maxDecimals = 4;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final plain = clean(newValue.text);
    if (plain.replaceAll('-', '').split('.').first.length > _maxWholeDigits) {
      return oldValue;
    }
    final text = group(plain);
    // Keep the cursor after the same digit, whatever the commas did.
    final end = newValue.selection.end;
    final before = clean(
      newValue.text.substring(0, end < 0 ? newValue.text.length : end),
    ).length;
    var offset = 0;
    for (var seen = 0; offset < text.length && seen < before; offset++) {
      if (text[offset] != ',') seen++;
    }
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: offset),
    );
  }

  /// The number as plain text, ready for the calculator.
  String clean(String text) {
    final result = StringBuffer();
    var hasPoint = false;
    var decimals = 0;
    for (final character in text.split('')) {
      if (character == '-' && allowNegative && result.isEmpty) {
        result.write('-');
      } else if (character == '.' && allowDecimal && !hasPoint) {
        hasPoint = true;
        result.write('.');
      } else if (RegExp('[0-9]').hasMatch(character)) {
        if (hasPoint && ++decimals > _maxDecimals) continue;
        result.write(character);
      }
    }
    return result.toString();
  }

  static String group(String plain) {
    final isNegative = plain.startsWith('-');
    final parts = (isNegative ? plain.substring(1) : plain).split('.');
    var whole = parts.first;
    if (whole.length > 1) {
      whole = whole.replaceFirst(RegExp('^0+(?=[0-9])'), '');
    }
    if (whole.length > 3) {
      final head = whole.substring(0, whole.length - 3);
      final grouped = head.replaceAllMapped(
        RegExp(r'(\d)(?=(\d\d)+$)'),
        (match) => '${match[1]},',
      );
      whole = '$grouped,${whole.substring(whole.length - 3)}';
    }
    return [
      isNegative ? '-$whole' : whole,
      if (parts.length > 1) parts[1],
    ].join('.');
  }
}
