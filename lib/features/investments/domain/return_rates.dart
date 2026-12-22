import 'dart:math' as math;

import 'package:decimal/decimal.dart';

import '../../../core/money/invalid_input.dart';
import '../../../core/money/money_math.dart';

/// Money put in is negative, money received is positive.
class CashFlow {
  const CashFlow(this.date, this.amount);

  final DateTime date;
  final Decimal amount;
}

/// Yearly growth rates. The answers are percentages, not money, and need
/// fractional powers, so these use floating point.
class ReturnRates {
  const ReturnRates();

  /// (end ÷ start)^(1 ÷ years) − 1, in percent.
  double cagr({
    required Decimal start,
    required Decimal end,
    required int months,
  }) {
    checkRange('start', start, min: one);
    checkRange('end', end);
    checkMonths('years', months);
    final ratio = divide(end, start).toDouble();
    return (math.pow(ratio, 12 / months) - 1) * 100;
  }

  /// The yearly rate r at which every cash flow, discounted to the first date,
  /// adds up to nothing: Σ amount ÷ (1 + r)^(days ÷ 365) = 0. In percent.
  double xirr(List<CashFlow> flows) {
    final hasIn = flows.any((flow) => flow.amount < zero);
    final hasOut = flows.any((flow) => flow.amount > zero);
    if (!hasIn || !hasOut) {
      throw const InvalidInput(
        'flows',
        'Add at least one investment and one amount received',
      );
    }
    final sorted = [...flows]..sort((a, b) => a.date.compareTo(b.date));
    final first = _day(sorted.first.date);
    final terms = [
      for (final flow in sorted)
        (_day(flow.date) - first) / 365 > 0
            ? ((_day(flow.date) - first) / 365, flow.amount.toDouble())
            : (0.0, flow.amount.toDouble()),
    ];
    if (terms.last.$1 == 0) {
      throw const InvalidInput('flows', 'Use at least two different dates');
    }

    double worth(double rate) => terms.fold(
      0,
      (sum, term) => sum + term.$2 / math.pow(1 + rate, term.$1),
    );

    // Look outwards from 0% for the nearest change of sign, then halve.
    const steps = [
      -0.999999, -0.99, -0.9, -0.75, -0.5, -0.25, -0.1, //
      0.0, 0.1, 0.25, 0.5, 1.0, 2.0, 5.0, 10.0, 100.0, 1000.0,
    ];
    final brackets = [
      for (var i = 1; i < steps.length; i++)
        if (worth(steps[i - 1]) * worth(steps[i]) <= 0)
          (steps[i - 1], steps[i]),
    ]..sort((a, b) => _distance(a).compareTo(_distance(b)));
    if (brackets.isEmpty) {
      throw const InvalidInput(
        'flows',
        'No yearly rate fits these amounts. Check the signs and dates',
      );
    }
    var (low, high) = brackets.first;
    final lowSign = worth(low).sign;
    for (var i = 0; i < 200; i++) {
      final middle = (low + high) / 2;
      if (worth(middle).sign == lowSign) {
        low = middle;
      } else {
        high = middle;
      }
    }
    return (low + high) / 2 * 100;
  }

  static double _distance((double, double) range) =>
      math.min(range.$1.abs(), range.$2.abs());

  /// Whole days, without daylight-saving shifts.
  static int _day(DateTime date) =>
      DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;
}
