import '../../../core/format/indian_format.dart';
import '../../calculators/domain/entities/input_field.dart';
import '../../calculators/domain/entities/report.dart';
import '../domain/scheme_rules.dart';

InputField schemeRateField(SchemeRules rules) => InputField.percent(
  'rate',
  'Interest rate a year',
  '${rules.annualRate}',
  max: '15',
  helper: 'Filled in with the notified rate.',
  slider: const SliderRange(5, 10, 0.1),
);

RulesStamp schemeStamp(SchemeRules rules, DateTime today) => RulesStamp(
  period:
      '${IndianFormat.percent(rules.annualRate)}, notified for '
      '${IndianFormat.date(rules.rateFrom)} to '
      '${IndianFormat.date(rules.rateTo)}',
  source: rules.source,
  checked: IndianFormat.date(rules.checkedOn),
  warning: rules.coversDate(today)
      ? null
      : 'The government may have announced a new rate since then. Check it '
            'and change the rate above if it has.',
);
