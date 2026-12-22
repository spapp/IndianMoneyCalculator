import 'package:decimal/decimal.dart';

import '../../../core/money/invalid_input.dart';
import '../../../core/money/money_math.dart';

class DiscountResult {
  const DiscountResult({required this.price, required this.toPay});

  final Decimal price;
  final Decimal toPay;

  Decimal get saved => price - toPay;

  /// The single discount that would give the same price, in percent.
  Decimal get effectivePercent =>
      price == zero ? zero : divide(saved * hundred, price);
}

class PercentageEngine {
  const PercentageEngine();

  /// A second discount applies to the already reduced price, so 20% and then
  /// 10% is 28% off, not 30%.
  DiscountResult discount({
    required Decimal price,
    required Decimal percent,
    required Decimal extraPercent,
  }) {
    checkRange('price', price);
    checkRange('percent', percent, max: hundred);
    checkRange('extraPercent', extraPercent, max: hundred);
    final first = price - percentOf(price, percent);
    return DiscountResult(
      price: price,
      toPay: Rounding.paise.apply(first - percentOf(first, extraPercent)),
    );
  }

  /// [percent] % of [value].
  Decimal of(Decimal percent, Decimal value) => percentOf(value, percent);

  /// What percent [part] is of [whole].
  Decimal share(Decimal part, Decimal whole) {
    if (whole == zero) {
      throw const InvalidInput('second', 'Can’t be zero');
    }
    return divide(part * hundred, whole);
  }

  /// The rise (or fall, if negative) from [from] to [to], in percent.
  Decimal change(Decimal from, Decimal to) {
    if (from == zero) {
      throw const InvalidInput('first', 'Can’t be zero');
    }
    return divide((to - from) * hundred, from.abs());
  }
}
