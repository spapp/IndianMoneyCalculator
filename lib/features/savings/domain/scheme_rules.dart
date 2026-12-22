import 'package:decimal/decimal.dart';

enum Scheme { ppf, sukanya, nsc, scss }

/// One government scheme's rules, with the dates its rate is notified for.
class SchemeRules {
  const SchemeRules({
    required this.scheme,
    required this.annualRate,
    required this.rateFrom,
    required this.rateTo,
    required this.minDeposit,
    required this.maxDeposit,
    required this.depositYears,
    required this.termYears,
    required this.source,
    required this.checkedOn,
  });

  final Scheme scheme;
  final Decimal annualRate;

  /// The quarter [annualRate] is notified for, both days included.
  final DateTime rateFrom;
  final DateTime rateTo;

  /// Yearly limits for PPF and Sukanya, per deposit for NSC and SCSS.
  final Decimal minDeposit;
  final Decimal? maxDeposit;

  /// Years in which money can go in.
  final int depositYears;
  final int termYears;
  final String source;
  final DateTime checkedOn;

  bool coversDate(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    return !day.isBefore(rateFrom) && !day.isAfter(rateTo);
  }
}

abstract interface class SchemeRulesRepository {
  SchemeRules rulesFor(Scheme scheme);
}
