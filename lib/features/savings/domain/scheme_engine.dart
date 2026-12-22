import 'package:decimal/decimal.dart';

import '../../../core/money/interest.dart';
import '../../../core/money/invalid_input.dart';
import '../../../core/money/money_math.dart';
import 'scheme_rules.dart';

enum DepositTiming { onceAYear, everyMonth }

class SchemeResult {
  const SchemeResult(this.points);

  final List<GrowthPoint> points;

  Decimal get deposited => points.last.invested;
  Decimal get maturity => points.last.value;
  Decimal get interest => maturity - deposited;
}

class PayoutResult {
  const PayoutResult({required this.perQuarter, required this.total});

  final Decimal perQuarter;
  final Decimal total;
}

/// Government small savings schemes, at one rate for the whole term.
class SchemeEngine {
  const SchemeEngine();

  static final maxRate = dec('15');

  /// PPF and Sukanya Samriddhi. Interest for a month is worked out on the
  /// balance after the 5th, and added once a year. A yearly deposit is taken
  /// to go in by 5 April; monthly ones by the 5th.
  ///
  /// [extraYears] extends PPF with deposits, in blocks of five.
  SchemeResult yearlyScheme({
    required SchemeRules rules,
    required Decimal perYear,
    required Decimal annualRate,
    required DepositTiming timing,
    int extraYears = 0,
  }) {
    checkRange(
      'deposit',
      perYear,
      min: rules.minDeposit,
      max: rules.maxDeposit,
    );
    checkRange('rate', annualRate, max: maxRate);
    if (extraYears < 0 || extraYears % 5 != 0) {
      throw const InvalidInput('extension', 'Extend in blocks of five years');
    }

    final monthly = timing == DepositTiming.everyMonth
        ? divide(perYear, dec('12'))
        : zero;
    var balance = zero;
    var deposited = zero;
    final points = <GrowthPoint>[];
    for (var year = 1; year <= rules.termYears + extraYears; year++) {
      final paysIn = year <= rules.depositYears + extraYears;
      final Decimal interestBase;
      if (paysIn && timing == DepositTiming.everyMonth) {
        // 12 months of the opening balance, plus instalments that were there
        // for 12, 11, … 1 months: 78 in all.
        interestBase = balance * dec('12') + monthly * dec('78');
      } else {
        interestBase = (balance + (paysIn ? perYear : zero)) * dec('12');
      }
      final interest = Rounding.paise.apply(
        divide(interestBase * annualRate, dec('1200')),
      );
      if (paysIn) deposited += perYear;
      balance += (paysIn ? perYear : zero) + interest;
      points.add(
        GrowthPoint(months: year * 12, invested: deposited, value: balance),
      );
    }
    return SchemeResult(points);
  }

  /// National Savings Certificate: compounded yearly, paid at the end.
  SchemeResult certificate({
    required SchemeRules rules,
    required Decimal amount,
    required Decimal annualRate,
  }) {
    checkRange('amount', amount, min: rules.minDeposit, max: rules.maxDeposit);
    checkRange('rate', annualRate, max: maxRate);
    return SchemeResult([
      for (var year = 1; year <= rules.termYears; year++)
        GrowthPoint(
          months: year * 12,
          invested: amount,
          value: Rounding.paise.apply(
            compoundValue(
              principal: amount,
              annualRate: annualRate,
              months: year * 12,
              compounding: Compounding.yearly,
            ),
          ),
        ),
    ]);
  }

  /// Senior Citizens' Savings Scheme: simple interest paid out every quarter.
  PayoutResult quarterlyPayout({
    required SchemeRules rules,
    required Decimal amount,
    required Decimal annualRate,
  }) {
    checkRange('amount', amount, min: rules.minDeposit, max: rules.maxDeposit);
    checkRange('rate', annualRate, max: maxRate);
    final perQuarter = Rounding.rupee.apply(
      simpleInterest(amount, annualRate, 3),
    );
    return PayoutResult(
      perQuarter: perQuarter,
      total: perQuarter * Decimal.fromInt(rules.termYears * 4),
    );
  }
}
