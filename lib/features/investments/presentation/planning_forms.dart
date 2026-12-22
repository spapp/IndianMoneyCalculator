import '../../../core/format/indian_format.dart';
import '../../../core/money/money_math.dart';
import '../../calculators/domain/entities/calculator_form.dart';
import '../../calculators/domain/entities/input_field.dart';
import '../../calculators/domain/entities/report.dart';
import '../../calculators/presentation/form_parts.dart';
import '../domain/investment_engine.dart';

const _inflation = InputField.percent(
  'inflation',
  'Prices rise a year by',
  '6',
  helper: 'Your own assumption.',
  slider: SliderRange(0, 15, 0.5),
);

class InflationForm implements CalculatorForm {
  const InflationForm();

  static final _fields = [
    const InputField.money(
      'amount',
      'Cost today',
      '100000',
      slider: SliderRange(1000, 5000000, 1000),
    ),
    _inflation,
    yearsField('10'),
  ];

  @override
  List<InputField> fields(DateTime today) => _fields;

  @override
  CalculationReport calculate(FormValues values, DateTime today) {
    const engine = InvestmentEngine();
    final amount = values.number('amount');
    final rate = values.number('inflation');
    final years = values.whole('years');
    final cost = engine.futureCost(amount, rate, years);
    final power = engine.futureBuyingPower(amount, rate, years);
    final span = IndianFormat.duration(years * 12);
    return CalculationReport(
      headline: Figure('Cost after $span', IndianFormat.rupees(cost)),
      comment:
          'Kept as cash, today’s ${IndianFormat.shortRupees(amount.toDouble())} '
          'would buy what ${IndianFormat.shortRupees(power.toDouble())} buys '
          'now.',
      figures: [
        Figure('Cost today', IndianFormat.rupees(amount)),
        Figure('Price rise', IndianFormat.rupees(cost - amount)),
        Figure('Cost after $span', IndianFormat.rupees(cost), isTotal: true),
      ],
      chart: GrowthChart(
        baseLabel: 'Cost today',
        valueLabel: 'Cost then',
        points: [
          for (var year = 0; year <= years; year++)
            ChartPoint(
              year.toDouble(),
              amount.toDouble(),
              year == 0
                  ? amount.toDouble()
                  : engine.futureCost(amount, rate, year).toDouble(),
            ),
        ],
      ),
      notes: const [
        'Prices rise by the same percent every year. Real inflation changes, '
            'and school and hospital costs often rise faster.',
      ],
    );
  }
}

class GoalForm implements CalculatorForm {
  const GoalForm();

  static final _fields = [
    const InputField.money(
      'amount',
      'What the goal costs today',
      '1000000',
      min: '1000',
      slider: SliderRange(50000, 20000000, 50000),
    ),
    yearsField('10'),
    _inflation,
    const InputField.percent(
      'rate',
      'Return you expect a year',
      '12',
      helper: 'Your own assumption, not a prediction.',
      slider: SliderRange(1, 30, 0.5),
    ),
    const InputField.money(
      'savings',
      'Already saved for it',
      '0',
      optional: true,
      slider: SliderRange(0, 5000000, 10000),
    ),
  ];

  @override
  List<InputField> fields(DateTime today) => _fields;

  @override
  CalculationReport calculate(FormValues values, DateTime today) {
    final years = values.whole('years');
    final result = const InvestmentEngine().goal(
      targetToday: values.number('amount'),
      inflation: values.number('inflation'),
      annualReturn: values.number('rate'),
      years: years,
      savings: values.number('savings'),
    );
    final isCovered = result.oneTime == zero;
    return CalculationReport(
      headline: Figure(
        'Invest every month',
        IndianFormat.rupees(result.monthly),
      ),
      comment: isCovered
          ? 'What you have already saved should be enough, if the return '
                'holds.'
          : 'Or ${IndianFormat.rupees(result.oneTime)} once, today.',
      figures: [
        Figure(
          'Goal after ${IndianFormat.duration(years * 12)}',
          IndianFormat.rupees(result.futureTarget),
        ),
        Figure(
          'Your savings may become',
          IndianFormat.rupees(result.savingsWillBe),
        ),
        Figure('Monthly investment', IndianFormat.rupees(result.monthly)),
        Figure('Or one investment today', IndianFormat.rupees(result.oneTime)),
      ],
      notes: const [
        assumedReturnNote,
        'Amounts are rounded up to a whole rupee so the goal isn’t missed.',
        'Tax on the gains is not included.',
      ],
    );
  }
}
