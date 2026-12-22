import 'package:decimal/decimal.dart';

import 'money_math.dart';

enum Compounding {
  monthly(12, 'Monthly'),
  quarterly(4, 'Quarterly'),
  halfYearly(2, 'Half-yearly'),
  yearly(1, 'Yearly');

  const Compounding(this.perYear, this.label);

  final int perYear;
  final String label;

  int get months => 12 ~/ perYear;
}

/// The balance and invested amount at the end of a year (or of a shorter last
/// year).
class GrowthPoint {
  const GrowthPoint({
    required this.months,
    required this.invested,
    required this.value,
  });

  final int months;
  final Decimal invested;
  final Decimal value;
}

/// Interest rate for one period, as a fraction: rate% ÷ 100 ÷ periods a year.
Decimal periodRate(Decimal annualRate, int periodsPerYear) =>
    divide(annualRate, Decimal.fromInt(100 * periodsPerYear));

/// Simple interest: P × r × t.
Decimal simpleInterest(Decimal principal, Decimal annualRate, int months) =>
    divide(principal * annualRate * Decimal.fromInt(months), dec('1200'));

/// Compound growth: P × (1 + r/n)^(whole periods). Months left over after the
/// last whole period earn simple interest, as banks do.
Decimal compoundValue({
  required Decimal principal,
  required Decimal annualRate,
  required int months,
  required Compounding compounding,
}) {
  final periods = months ~/ compounding.months;
  final spare = months % compounding.months;
  final compounded =
      principal *
      power(one + periodRate(annualRate, compounding.perYear), periods);
  return compounded + simpleInterest(compounded, annualRate, spare);
}

/// What the rate is worth over a year once compounding is counted, in %.
Decimal effectiveYearlyRate(Decimal annualRate, Compounding compounding) =>
    (power(
              one + periodRate(annualRate, compounding.perYear),
              compounding.perYear,
            ) -
            one)
        .shift(2);

/// Month counts at which growth is reported: every 12th, and the last.
Iterable<int> yearEnds(int months) sync* {
  for (var month = 12; month < months; month += 12) {
    yield month;
  }
  yield months;
}
