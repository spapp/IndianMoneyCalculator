import 'package:decimal/decimal.dart';

import 'invalid_input.dart';

/// Digits kept after the point while a calculation is running. Money is only
/// rounded to paise or rupees at the end, by a named [Rounding] rule.
const workingScale = 30;

Decimal dec(String value) => Decimal.parse(value);

final Decimal zero = Decimal.zero;
final Decimal one = Decimal.one;
final Decimal hundred = Decimal.fromInt(100);

/// How a money amount is rounded. Halves always round up (away from zero).
enum Rounding {
  /// To the paisa: loan interest, deposits, GST.
  paise(2),

  /// To the whole rupee.
  rupee(0),

  /// To a multiple of ₹10: taxable income and income tax.
  tenRupees(-1);

  const Rounding(this.scale);

  final int scale;

  Decimal apply(Decimal amount) => scale >= 0
      ? amount.round(scale: scale)
      : amount.shift(scale).round().shift(-scale);
}

/// a ÷ b, kept to [workingScale] digits.
Decimal divide(Decimal a, Decimal b) => (a / b)
    .toDecimal(scaleOnInfinitePrecision: workingScale)
    .round(scale: workingScale);

/// [percent] of [amount].
Decimal percentOf(Decimal amount, Decimal percent) =>
    amount * percent.shift(-2);

/// base^exponent for a whole, non-negative exponent.
Decimal power(Decimal base, int exponent) {
  assert(exponent >= 0);
  var result = one;
  var factor = base;
  for (var left = exponent; left > 0; left >>= 1) {
    if (left.isOdd) result = (result * factor).round(scale: workingScale);
    if (left > 1) factor = (factor * factor).round(scale: workingScale);
  }
  return result;
}

/// The positive [degree]th root of a number near 1, by Newton's method.
Decimal root(Decimal value, int degree) {
  assert(degree > 0 && value > zero);
  final n = Decimal.fromInt(degree);
  var guess = one;
  for (var step = 0; step < 100; step++) {
    final next = divide(
      guess * (n - one) + divide(value, power(guess, degree - 1)),
      n,
    );
    if ((next - guess).abs() <= Decimal.one.shift(4 - workingScale)) {
      return next;
    }
    guess = next;
  }
  return guess;
}

Decimal smaller(Decimal a, Decimal b) => a < b ? a : b;

Decimal atLeastZero(Decimal value) => value < zero ? zero : value;

/// Throws [InvalidInput] for [field] unless min ≤ value ≤ max.
void checkRange(String field, Decimal value, {Decimal? min, Decimal? max}) {
  if (value < (min ?? zero)) {
    throw InvalidInput(field, 'Must be ${min ?? 0} or more');
  }
  if (max != null && value > max) {
    throw InvalidInput(field, 'Must be $max or less');
  }
}

void checkMonths(String field, int months, {int min = 1, int max = 600}) {
  if (months < min || months > max) {
    throw InvalidInput(field, 'Choose between $min and $max months');
  }
}
