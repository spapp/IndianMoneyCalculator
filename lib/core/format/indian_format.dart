import 'package:decimal/decimal.dart';
import 'package:decimal/intl.dart';
import 'package:intl/intl.dart';

/// Numbers and dates the way they are written in India: ₹12,34,567.
abstract final class IndianFormat {
  static final _whole = DecimalFormatter(NumberFormat('#,##,##0', 'en_IN'));
  static final _paise = DecimalFormatter(NumberFormat('#,##,##0.00', 'en_IN'));
  static final _plain = DecimalFormatter(NumberFormat('#,##,##0.##', 'en_IN'));
  static final _date = DateFormat('d MMM y');

  /// Rounded to the whole rupee.
  static String rupees(Decimal amount) => _signed(amount.round(), _whole);

  /// With paise when there are any.
  static String exactRupees(Decimal amount) {
    final rounded = amount.round(scale: 2);
    return _signed(rounded, rounded.isInteger ? _whole : _paise);
  }

  /// ₹45,000 · ₹12.5 lakh · ₹1.25 crore
  static String shortRupees(num amount) {
    final size = amount.abs();
    final sign = amount < 0 ? '−' : '';
    String cut(double value) =>
        NumberFormat('#,##,##0.##', 'en_IN').format(value);
    if (size >= 1e7) return '$sign₹${cut(size / 1e7)} crore';
    if (size >= 1e5) return '$sign₹${cut(size / 1e5)} lakh';
    return '$sign₹${cut(size.roundToDouble())}';
  }

  static String number(Decimal value) => _plain.format(value.round(scale: 2));

  static String percent(Decimal value) => _percentText(value.toDouble());

  static String percentOf(double value) => _percentText(value);

  static String _percentText(double value) {
    final rounded = double.parse(value.toStringAsFixed(2));
    final text = NumberFormat('#,##,##0.##', 'en_IN').format(rounded.abs());
    return '${rounded < 0 ? '−' : ''}$text%';
  }

  static String duration(int months) {
    final years = months ~/ 12;
    final rest = months % 12;
    return [
      if (years > 0) '$years ${years == 1 ? 'year' : 'years'}',
      if (rest > 0 || years == 0) '$rest ${rest == 1 ? 'month' : 'months'}',
    ].join(' ');
  }

  static String date(DateTime date) => _date.format(date);

  static String _signed(Decimal amount, DecimalFormatter formatter) =>
      '${amount < Decimal.zero ? '−' : ''}₹${formatter.format(amount.abs())}';
}
