import '../../../core/format/indian_format.dart';
import '../../../core/money/interest.dart';
import '../../calculators/domain/entities/calculator_form.dart';
import '../../calculators/domain/entities/input_field.dart';
import '../../calculators/domain/entities/report.dart';
import '../../calculators/presentation/form_parts.dart';
import '../domain/deposit_engine.dart';

const _rate = InputField.percent(
  'rate',
  'Interest rate a year',
  '6.5',
  max: '30',
  helper: 'An example. Use the rate your bank offers for this time.',
  slider: SliderRange(2, 10, 0.05),
);

CalculationReport _report(
  DepositResult result,
  int months,
  List<String> notes, {
  required bool isOneTime,
}) => CalculationReport(
  headline: Figure('Maturity amount', IndianFormat.rupees(result.maturity)),
  comment:
      'After ${IndianFormat.duration(months)} you earn '
      '${IndianFormat.rupees(result.interest)} in interest.',
  figures: [
    Figure('You deposit', IndianFormat.rupees(result.deposited)),
    Figure('Interest', IndianFormat.rupees(result.interest)),
    Figure(
      'Rate with compounding',
      '${IndianFormat.percent(result.effectiveRate)} a year',
    ),
    Figure(
      'Maturity amount',
      IndianFormat.rupees(result.maturity),
      isTotal: true,
    ),
  ],
  chart: result.points.length > 2
      ? growthChart(result.points, isOneTime: isOneTime)
      : SplitChart([
          rupeePart('You deposit', result.deposited),
          rupeePart('Interest', result.interest),
        ]),
  tables: [if (result.points.length > 1) growthTable(result.points)],
  notes: [
    ...notes,
    'Your bank may count days, so its figure can differ by a few rupees.',
    'Tax on the interest (TDS) and early withdrawal penalties are not '
        'taken off.',
  ],
);

class FixedDepositForm implements CalculatorForm {
  const FixedDepositForm();

  static final _fields = [
    const InputField.money(
      'amount',
      'Deposit',
      '100000',
      min: '100',
      slider: SliderRange(5000, 5000000, 5000),
    ),
    _rate,
    ...termFields(years: '3', maxYears: 19, sliderMax: 10),
    InputField.choice('compounding', 'Interest is added', 'quarterly', [
      for (final option in Compounding.values)
        InputOption(option.name, option.label),
    ], helper: 'Most banks add it quarterly.'),
  ];

  @override
  List<InputField> fields(DateTime today) => _fields;

  @override
  CalculationReport calculate(FormValues values, DateTime today) {
    final months = termMonths(values);
    final compounding = Compounding.values.byName(values.choice('compounding'));
    return _report(
      const DepositEngine().fixed(
        amount: values.number('amount'),
        annualRate: values.number('rate'),
        months: months,
        compounding: compounding,
      ),
      months,
      const [
        'Interest is added back to the deposit. Months left over after the '
            'last whole period earn simple interest.',
      ],
      isOneTime: true,
    );
  }
}

class RecurringDepositForm implements CalculatorForm {
  const RecurringDepositForm();

  static final _fields = [
    const InputField.money(
      'monthly',
      'Deposited every month',
      '5000',
      min: '10',
      slider: SliderRange(500, 100000, 500),
    ),
    _rate,
    ...termFields(years: '5', maxYears: 19, sliderMax: 10),
  ];

  @override
  List<InputField> fields(DateTime today) => _fields;

  @override
  CalculationReport calculate(FormValues values, DateTime today) {
    final months = termMonths(values);
    return _report(
      const DepositEngine().recurring(
        monthly: values.number('monthly'),
        annualRate: values.number('rate'),
        months: months,
      ),
      months,
      const [
        'Interest is compounded every quarter, using the Indian Banks’ '
            'Association formula. Every instalment is paid on time.',
      ],
      isOneTime: false,
    );
  }
}
