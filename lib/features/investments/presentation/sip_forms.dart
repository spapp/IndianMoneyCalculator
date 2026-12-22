import '../../../core/format/indian_format.dart';
import '../../calculators/domain/entities/calculator_form.dart';
import '../../calculators/domain/entities/input_field.dart';
import '../../calculators/domain/entities/report.dart';
import '../../calculators/presentation/form_parts.dart';
import '../domain/investment_engine.dart';

const _return = InputField.percent(
  'rate',
  'Return you expect a year',
  '12',
  helper: 'Your own assumption, not a prediction.',
  slider: SliderRange(1, 30, 0.5),
);

CalculationReport _report(
  InvestmentResult result, {
  required int years,
  required List<String> notes,
  bool isOneTime = false,
}) => CalculationReport(
  headline: Figure(
    'Estimated value after ${IndianFormat.duration(years * 12)}',
    IndianFormat.rupees(result.value),
  ),
  comment:
      'You put in ${IndianFormat.shortRupees(result.invested.toDouble())} and '
      'it grows by ${IndianFormat.shortRupees(result.returns.toDouble())}, if '
      'the return holds.',
  figures: [
    Figure('You put in', IndianFormat.rupees(result.invested)),
    Figure('Estimated returns', IndianFormat.rupees(result.returns)),
    Figure('Estimated value', IndianFormat.rupees(result.value), isTotal: true),
  ],
  chart: growthChart(result.points, isOneTime: isOneTime),
  tables: [growthTable(result.points)],
  notes: [
    assumedReturnNote,
    ...notes,
    'Tax, fund expenses and exit loads are not taken off.',
  ],
);

class SipForm implements CalculatorForm {
  const SipForm({this.stepsUp = false});

  final bool stepsUp;

  static const _monthly = InputField.money(
    'monthly',
    'Invested every month',
    '10000',
    min: '100',
    slider: SliderRange(500, 200000, 500),
  );
  static const _stepUp = InputField.percent(
    'stepUp',
    'Raise it every year by',
    '10',
    slider: SliderRange(0, 30, 1),
  );

  @override
  List<InputField> fields(DateTime today) => [
    _monthly,
    if (stepsUp) _stepUp,
    _return,
    yearsField('15'),
  ];

  @override
  CalculationReport calculate(FormValues values, DateTime today) {
    final years = values.whole('years');
    final result = const InvestmentEngine().sip(
      monthly: values.number('monthly'),
      annualReturn: values.number('rate'),
      years: years,
      stepUp: stepsUp ? values.number('stepUp') : null,
    );
    return _report(
      result,
      years: years,
      notes: [
        'Money goes in at the start of each month and grows at one-twelfth of '
            'the yearly rate a month.',
        if (stepsUp) 'The instalment goes up after every 12 months.',
      ],
    );
  }
}

class LumpsumForm implements CalculatorForm {
  const LumpsumForm();

  static final _fields = [
    const InputField.money(
      'amount',
      'Invested once',
      '100000',
      min: '100',
      slider: SliderRange(5000, 5000000, 5000),
    ),
    _return,
    yearsField('10'),
  ];

  @override
  List<InputField> fields(DateTime today) => _fields;

  @override
  CalculationReport calculate(FormValues values, DateTime today) {
    final years = values.whole('years');
    final result = const InvestmentEngine().lumpsum(
      amount: values.number('amount'),
      annualReturn: values.number('rate'),
      years: years,
    );
    return _report(
      result,
      years: years,
      isOneTime: true,
      notes: const ['Growth is added once a year.'],
    );
  }
}
