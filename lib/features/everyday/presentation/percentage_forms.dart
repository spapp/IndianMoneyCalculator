import '../../../core/format/indian_format.dart';
import '../../calculators/domain/entities/calculator_form.dart';
import '../../calculators/domain/entities/input_field.dart';
import '../../calculators/domain/entities/report.dart';
import '../domain/percentages.dart';

class DiscountForm implements CalculatorForm {
  const DiscountForm();

  static const _fields = [
    InputField.money(
      'price',
      'Price',
      '2499',
      slider: SliderRange(50, 50000, 50),
    ),
    InputField.percent(
      'percent',
      'Discount',
      '20',
      slider: SliderRange(0, 100, 1),
    ),
    InputField.percent(
      'extraPercent',
      'Extra discount',
      '0',
      optional: true,
      helper: 'Such as a card offer, on the reduced price.',
      slider: SliderRange(0, 50, 1),
    ),
  ];

  @override
  List<InputField> fields(DateTime today) => _fields;

  @override
  CalculationReport calculate(FormValues values, DateTime today) {
    final result = const PercentageEngine().discount(
      price: values.number('price'),
      percent: values.number('percent'),
      extraPercent: values.number('extraPercent'),
    );
    return CalculationReport(
      headline: Figure('You pay', IndianFormat.exactRupees(result.toPay)),
      comment: 'You save ${IndianFormat.exactRupees(result.saved)}.',
      figures: [
        Figure('Price', IndianFormat.exactRupees(result.price)),
        Figure('You save', IndianFormat.exactRupees(result.saved)),
        Figure('Total discount', IndianFormat.percent(result.effectivePercent)),
        Figure(
          'You pay',
          IndianFormat.exactRupees(result.toPay),
          isTotal: true,
        ),
      ],
      notes: const [
        'The extra discount comes off the price after the first one.',
      ],
    );
  }
}

class PercentageForm implements CalculatorForm {
  const PercentageForm();

  static const _limit = '1000000000000';

  static const _fields = [
    InputField.choice('question', 'You want to know', 'of', [
      InputOption('of', 'A percent of a number'),
      InputOption('share', 'What percent one number is of another'),
      InputOption('change', 'The rise or fall between two numbers'),
    ]),
    InputField.percent(
      'percent',
      'Percent',
      '18',
      max: '100000',
      shownWhen: {
        'question': {'of'},
      },
    ),
    InputField.number(
      'value',
      'Of this number',
      '2500',
      min: '-1000000000000',
      max: _limit,
      shownWhen: {
        'question': {'of'},
      },
    ),
    InputField.number(
      'first',
      'First number',
      '80',
      min: '-1000000000000',
      max: _limit,
      shownWhen: {
        'question': {'share', 'change'},
      },
    ),
    InputField.number(
      'second',
      'Second number',
      '100',
      min: '-1000000000000',
      max: _limit,
      shownWhen: {
        'question': {'share', 'change'},
      },
    ),
  ];

  @override
  List<InputField> fields(DateTime today) => _fields;

  @override
  CalculationReport calculate(FormValues values, DateTime today) {
    const engine = PercentageEngine();
    if (values.choice('question') == 'of') {
      final percent = values.number('percent');
      final value = values.number('value');
      final part = engine.of(percent, value);
      return CalculationReport(
        headline: Figure(
          '${IndianFormat.percent(percent)} of ${IndianFormat.number(value)}',
          IndianFormat.number(part),
        ),
        figures: [
          Figure('Added on', IndianFormat.number(value + part)),
          Figure('Taken off', IndianFormat.number(value - part)),
        ],
        notes: const ['Shown to two decimal places.'],
      );
    }
    final first = values.number('first');
    final second = values.number('second');
    final names = [
      Figure('First number', IndianFormat.number(first)),
      Figure('Second number', IndianFormat.number(second)),
    ];
    if (values.choice('question') == 'share') {
      return CalculationReport(
        headline: Figure(
          '${IndianFormat.number(first)} out of ${IndianFormat.number(second)}',
          IndianFormat.percent(engine.share(first, second)),
        ),
        figures: names,
        notes: const ['First number ÷ second number × 100.'],
      );
    }
    final change = engine.change(first, second);
    return CalculationReport(
      headline: Figure(
        change.sign < 0 ? 'Fall' : 'Rise',
        IndianFormat.percent(change.abs()),
      ),
      figures: [
        ...names,
        Figure('Difference', IndianFormat.number(second - first)),
      ],
      notes: const ['(Second − first) ÷ first × 100.'],
    );
  }
}
