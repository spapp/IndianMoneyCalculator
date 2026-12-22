import '../../../core/format/indian_format.dart';
import '../../calculators/domain/entities/input_field.dart';
import '../../calculators/domain/entities/report.dart';
import '../domain/tax_engine.dart';
import '../domain/tax_rules.dart';

/// The year today falls in, or the newest one the app knows.
TaxYearRules currentTaxYear(TaxRulesRepository rules, DateTime today) =>
    rules.years.firstWhere(
      (year) => !today.isBefore(year.from),
      orElse: () => rules.years.last,
    );

InputField taxYearField(TaxRulesRepository rules, DateTime today) =>
    InputField.choice('year', 'Year', currentTaxYear(rules, today).id, [
      for (final year in rules.years) InputOption(year.id, year.id),
    ], helper: 'April to March.');

RulesStamp taxStamp(TaxYearRules year, DateTime today) => RulesStamp(
  period:
      '${year.label}, ${IndianFormat.date(year.from)} to '
      '${IndianFormat.date(year.to)}',
  source: year.source,
  checked: IndianFormat.date(year.checkedOn),
  warning: today.isAfter(year.to.add(const Duration(days: 1)))
      ? 'These are the rules for a year that has ended. For income earned '
            'now, check whether a newer year is available.'
      : null,
);

String regimeName(TaxRegime regime) =>
    regime == TaxRegime.newRegime ? 'New regime' : 'Old regime';

ReportTable slabTable(TaxRegime regime, TaxResult tax) => ReportTable(
  title: '${regimeName(regime)}, slab by slab',
  columns: const ['Income slab', 'Rate', 'Your income in it', 'Tax'],
  rows: [
    for (final line in tax.lines)
      ReportRow([
        line.upTo == null
            ? 'Above ${IndianFormat.shortRupees(line.from.toDouble())}'
            : '${IndianFormat.shortRupees(line.from.toDouble())} to '
                  '${IndianFormat.shortRupees(line.upTo!.toDouble())}',
        IndianFormat.percent(line.rate),
        IndianFormat.rupees(line.income),
        IndianFormat.rupees(line.tax),
      ]),
  ],
);
