import 'package:decimal/decimal.dart';

import '../../../core/format/indian_format.dart';
import '../../calculators/domain/entities/calculator_form.dart';
import '../../calculators/domain/entities/input_field.dart';
import '../../calculators/domain/entities/report.dart';
import '../../calculators/presentation/form_parts.dart';
import '../domain/investment_deduction.dart';
import '../domain/tax_rules.dart';
import 'tax_parts.dart';

/// Section 123 (earlier 80C).
class InvestmentDeductionForm implements CalculatorForm {
  const InvestmentDeductionForm(this.rules);

  final TaxRulesRepository rules;

  static const _items = {
    'epf': 'Your PF contribution',
    'ppf': 'PPF',
    'elss': 'Tax-saving mutual funds (ELSS)',
    'insurance': 'Life insurance premium',
    'homeLoan': 'Home loan principal',
    'tuition': 'Children’s tuition fees',
    'other': 'NSC, Sukanya, 5-year FD and others',
  };
  static const _examples = {'epf': '60000', 'ppf': '50000'};

  @override
  List<InputField> fields(DateTime today) => [
    taxYearField(rules, today),
    for (final MapEntry(:key, :value) in _items.entries)
      InputField.money(key, value, _examples[key] ?? '0', optional: true),
    const InputField.choice('slab', 'Your highest tax slab', '20', [
      InputOption('5', '5%'),
      InputOption('20', '20%'),
      InputOption('30', '30%'),
    ], helper: 'In the old regime.'),
  ];

  @override
  CalculationReport calculate(FormValues values, DateTime today) {
    final year = rules.byId(values.choice('year'));
    final amounts = <String, Decimal>{
      for (final key in _items.keys) key: values.number(key),
    };
    final result = const AddUpInvestments()(amounts, year.limits.investments);
    final saved = result.taxSaved(
      slabRate: values.number('slab'),
      cess: year.cess,
    );
    return CalculationReport(
      headline: Figure('You can deduct', IndianFormat.rupees(result.allowed)),
      comment: result.roomLeft.sign > 0
          ? 'You can still add ${IndianFormat.rupees(result.roomLeft)} '
                'this year.'
          : 'You have used the full limit.',
      figures: [
        Figure('Total of these', IndianFormat.rupees(result.total)),
        Figure('Yearly limit', IndianFormat.rupees(result.limit)),
        if (result.aboveLimit.sign > 0)
          Figure('Above the limit', IndianFormat.rupees(result.aboveLimit)),
        Figure('Tax this can save', IndianFormat.rupees(saved), isTotal: true),
      ],
      chart: SplitChart([
        rupeePart('Used', result.allowed),
        rupeePart('Left', result.roomLeft),
      ]),
      notes: [
        '${year.sections.investments}. It counts only in the old regime.',
        'The tax saved assumes all of the deduction falls in the slab you '
            'chose, and includes the '
            '${IndianFormat.percent(year.cess)} cess.',
        'Each investment has its own conditions, such as a lock-in period or '
            'a limit on the insurance premium.',
      ],
      rules: taxStamp(year, today),
    );
  }
}
