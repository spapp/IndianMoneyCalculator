import '../../../core/money/money_math.dart';
import '../domain/scheme_rules.dart';

/// Rates for 1 October to 31 December 2026, unchanged from the quarter before.
/// The government reviews them every quarter: when a new one is announced,
/// update [_from], [_to], [_checked] and any rate that changed.
class BundledSchemeRules implements SchemeRulesRepository {
  const BundledSchemeRules();

  static final _from = DateTime(2026, 10);
  static final _to = DateTime(2026, 12, 31);
  static final _checked = DateTime(2026, 12, 22);
  static const _source =
      'Ministry of Finance, small savings rates, 30 September 2026';

  static final _rules = {
    Scheme.ppf: SchemeRules(
      scheme: Scheme.ppf,
      annualRate: dec('7.1'),
      rateFrom: _from,
      rateTo: _to,
      minDeposit: dec('500'),
      maxDeposit: dec('150000'),
      depositYears: 15,
      termYears: 15,
      source: _source,
      checkedOn: _checked,
    ),
    Scheme.sukanya: SchemeRules(
      scheme: Scheme.sukanya,
      annualRate: dec('8.2'),
      rateFrom: _from,
      rateTo: _to,
      minDeposit: dec('250'),
      maxDeposit: dec('150000'),
      depositYears: 15,
      termYears: 21,
      source: _source,
      checkedOn: _checked,
    ),
    Scheme.nsc: SchemeRules(
      scheme: Scheme.nsc,
      annualRate: dec('7.7'),
      rateFrom: _from,
      rateTo: _to,
      minDeposit: dec('1000'),
      maxDeposit: null,
      depositYears: 1,
      termYears: 5,
      source: _source,
      checkedOn: _checked,
    ),
    Scheme.scss: SchemeRules(
      scheme: Scheme.scss,
      annualRate: dec('8.2'),
      rateFrom: _from,
      rateTo: _to,
      minDeposit: dec('1000'),
      maxDeposit: dec('3000000'),
      depositYears: 1,
      termYears: 5,
      source: _source,
      checkedOn: _checked,
    ),
  };

  @override
  SchemeRules rulesFor(Scheme scheme) => _rules[scheme]!;
}
