import 'package:decimal/decimal.dart';

import '../../../core/money/interest.dart';
import '../../../core/money/money_math.dart';

class InvestmentResult {
  const InvestmentResult(this.points);

  /// One per year. Never empty.
  final List<GrowthPoint> points;

  Decimal get invested => points.last.invested;
  Decimal get value => points.last.value;
  Decimal get returns => value - invested;
}

class GoalResult {
  const GoalResult({
    required this.futureTarget,
    required this.savingsWillBe,
    required this.monthly,
    required this.oneTime,
  });

  final Decimal futureTarget;
  final Decimal savingsWillBe;

  /// Either of these alone reaches the goal.
  final Decimal monthly;
  final Decimal oneTime;
}

/// Growth at a rate the user assumes. Nothing here predicts a market.
class InvestmentEngine {
  const InvestmentEngine();

  /// Monthly investing. Each instalment goes in at the start of a month and
  /// grows at rate ÷ 12 a month, so with a fixed instalment
  ///
  ///     value = P × ((1 + i)^n − 1) ÷ i × (1 + i)
  ///
  /// [stepUp] raises the instalment by that percent after every 12 months.
  InvestmentResult sip({
    required Decimal monthly,
    required Decimal annualReturn,
    required int years,
    Decimal? stepUp,
  }) {
    checkRange('monthly', monthly, min: one);
    _checkGrowth(annualReturn, years);
    final raise = stepUp ?? zero;
    checkRange('stepUp', raise, max: hundred);

    final factor = one + periodRate(annualReturn, 12);
    var instalment = monthly;
    var invested = zero;
    var value = zero;
    final points = <GrowthPoint>[];
    for (var month = 1; month <= years * 12; month++) {
      invested += instalment;
      value = ((value + instalment) * factor).round(scale: workingScale);
      if (month % 12 == 0) {
        points.add(_point(month, invested, value));
        instalment = Rounding.paise.apply(
          instalment + percentOf(instalment, raise),
        );
      }
    }
    return InvestmentResult(points);
  }

  /// One investment, compounded yearly: P × (1 + r)^years.
  InvestmentResult lumpsum({
    required Decimal amount,
    required Decimal annualReturn,
    required int years,
  }) {
    checkRange('amount', amount, min: one);
    _checkGrowth(annualReturn, years);
    final factor = one + annualReturn.shift(-2);
    return InvestmentResult([
      for (var year = 1; year <= years; year++)
        _point(year * 12, amount, amount * power(factor, year)),
    ]);
  }

  /// What [amount] of today's money becomes at a steady yearly price rise.
  Decimal futureCost(Decimal amount, Decimal inflation, int years) {
    checkRange('amount', amount, min: one);
    _checkGrowth(inflation, years, rateField: 'inflation');
    return Rounding.paise.apply(
      amount * power(one + inflation.shift(-2), years),
    );
  }

  /// What [amount] kept as cash would buy later, in today's prices.
  Decimal futureBuyingPower(Decimal amount, Decimal inflation, int years) {
    checkRange('amount', amount, min: one);
    _checkGrowth(inflation, years, rateField: 'inflation');
    return Rounding.paise.apply(
      divide(amount, power(one + inflation.shift(-2), years)),
    );
  }

  /// The monthly SIP, or the single investment, that reaches a goal priced in
  /// today's money. Amounts are rounded up so the goal isn't missed.
  GoalResult goal({
    required Decimal targetToday,
    required Decimal inflation,
    required Decimal annualReturn,
    required int years,
    required Decimal savings,
  }) {
    checkRange('savings', savings);
    _checkGrowth(annualReturn, years);
    final target = futureCost(targetToday, inflation, years);
    final growth = power(one + annualReturn.shift(-2), years);
    final savingsWillBe = Rounding.paise.apply(savings * growth);
    final gap = atLeastZero(target - savingsWillBe);

    final rate = periodRate(annualReturn, 12);
    final months = years * 12;
    final perRupee = rate == zero
        ? Decimal.fromInt(months)
        : divide(power(one + rate, months) - one, rate) * (one + rate);
    return GoalResult(
      futureTarget: target,
      savingsWillBe: savingsWillBe,
      monthly: divide(gap, perRupee).ceil(),
      oneTime: divide(gap, growth).ceil(),
    );
  }

  static GrowthPoint _point(int months, Decimal invested, Decimal value) =>
      GrowthPoint(
        months: months,
        invested: invested,
        value: Rounding.paise.apply(value),
      );

  static void _checkGrowth(
    Decimal rate,
    int years, {
    String rateField = 'rate',
  }) {
    checkRange(rateField, rate, max: hundred);
    checkMonths('years', years * 12, min: 12);
  }
}
