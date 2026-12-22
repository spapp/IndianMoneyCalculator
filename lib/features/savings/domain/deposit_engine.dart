import 'package:decimal/decimal.dart';

import '../../../core/money/interest.dart';
import '../../../core/money/money_math.dart';

class DepositResult {
  const DepositResult({required this.points, required this.effectiveRate});

  final List<GrowthPoint> points;

  /// Yearly rate once compounding is counted, in percent.
  final Decimal effectiveRate;

  Decimal get deposited => points.last.invested;
  Decimal get maturity => points.last.value;
  Decimal get interest => maturity - deposited;
}

/// Bank and post office deposits.
class DepositEngine {
  const DepositEngine();

  static final maxRate = dec('30');

  /// Fixed deposit with interest added back: see [compoundValue].
  DepositResult fixed({
    required Decimal amount,
    required Decimal annualRate,
    required int months,
    required Compounding compounding,
  }) {
    checkRange('amount', amount, min: one);
    checkRange('rate', annualRate, max: maxRate);
    checkMonths('years', months, max: 240);
    return DepositResult(
      effectiveRate: effectiveYearlyRate(annualRate, compounding),
      points: [
        for (final month in yearEnds(months))
          GrowthPoint(
            months: month,
            invested: amount,
            value: Rounding.paise.apply(
              compoundValue(
                principal: amount,
                annualRate: annualRate,
                months: month,
                compounding: compounding,
              ),
            ),
          ),
      ],
    );
  }

  /// Recurring deposit, compounded quarterly. The Indian Banks' Association
  /// formula: each instalment grows by (1 + r/4) every three months, so by the
  /// cube root of that every month.
  ///
  ///     M = R × ((1 + i)^q − 1) ÷ (1 − (1 + i)^(−1/3)),  i = r ÷ 400
  DepositResult recurring({
    required Decimal monthly,
    required Decimal annualRate,
    required int months,
  }) {
    checkRange('monthly', monthly, min: one);
    checkRange('rate', annualRate, max: maxRate);
    checkMonths('years', months, min: 3, max: 240);
    final factor = root(one + periodRate(annualRate, 4), 3);
    var value = zero;
    final points = <GrowthPoint>[];
    for (var month = 1; month <= months; month++) {
      value = ((value + monthly) * factor).round(scale: workingScale);
      if (month % 12 == 0 || month == months) {
        points.add(
          GrowthPoint(
            months: month,
            invested: monthly * Decimal.fromInt(month),
            value: Rounding.paise.apply(value),
          ),
        );
      }
    }
    return DepositResult(
      points: points,
      effectiveRate: effectiveYearlyRate(annualRate, Compounding.quarterly),
    );
  }
}
