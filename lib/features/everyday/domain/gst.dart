import 'package:decimal/decimal.dart';

import '../../../core/money/money_math.dart';

class GstRateRule {
  const GstRateRule({required this.rate, required this.from, required this.to});

  final Decimal rate;
  final DateTime from;

  /// Null while the rate is still in use.
  final DateTime? to;

  bool get isCurrent => to == null;
}

abstract interface class GstRatesRepository {
  List<GstRateRule> get rates;

  String get source;

  DateTime get checkedOn;
}

class GstResult {
  const GstResult({
    required this.beforeTax,
    required this.cgst,
    required this.sgst,
    required this.igst,
  });

  final Decimal beforeTax;
  final Decimal cgst;
  final Decimal sgst;
  final Decimal igst;

  Decimal get gst => cgst + sgst + igst;
  Decimal get total => beforeTax + gst;
}

/// Adds GST to a price, or takes it out of one.
///
///     add:     tax = price × rate ÷ 100
///     take out: price before tax = total ÷ (1 + rate ÷ 100)
///
/// Tax is rounded to the paisa. Within a state it is half CGST, half SGST;
/// between states it is all IGST.
class GstEngine {
  const GstEngine();

  GstResult calculate({
    required Decimal amount,
    required Decimal rate,
    required bool amountIncludesTax,
    required bool betweenStates,
  }) {
    checkRange('amount', amount);
    checkRange('rate', rate, max: hundred);
    if (!amountIncludesTax) {
      final half = Rounding.paise.apply(percentOf(amount, rate) * dec('0.5'));
      return GstResult(
        beforeTax: amount,
        cgst: betweenStates ? zero : half,
        sgst: betweenStates ? zero : half,
        igst: betweenStates
            ? Rounding.paise.apply(percentOf(amount, rate))
            : zero,
      );
    }
    final before = Rounding.paise.apply(divide(amount, one + rate.shift(-2)));
    final tax = amount - before;
    final cgst = Rounding.paise.apply(tax * dec('0.5'));
    return GstResult(
      beforeTax: before,
      cgst: betweenStates ? zero : cgst,
      sgst: betweenStates ? zero : tax - cgst,
      igst: betweenStates ? tax : zero,
    );
  }
}
