import '../../../core/format/indian_format.dart';
import '../../../core/money/money_math.dart';
import '../../calculators/domain/entities/calculator_form.dart';
import '../../calculators/domain/entities/input_field.dart';
import '../../calculators/domain/entities/report.dart';
import '../domain/gst.dart';

class GstForm implements CalculatorForm {
  const GstForm(this.repository);

  final GstRatesRepository repository;

  static const _custom = 'other';

  @override
  List<InputField> fields(DateTime today) => [
    const InputField.choice('mode', 'The price', 'add', [
      InputOption('add', 'Doesn’t include GST'),
      InputOption('remove', 'Includes GST'),
    ]),
    const InputField.money(
      'amount',
      'Price',
      '1000',
      min: '0',
      slider: SliderRange(0, 100000, 100),
    ),
    InputField.choice('slab', 'GST rate', '18', [
      for (final rule in repository.rates)
        InputOption(
          '${rule.rate}',
          rule.isCurrent
              ? IndianFormat.percent(rule.rate)
              : '${IndianFormat.percent(rule.rate)} (old)',
        ),
      const InputOption(_custom, 'Other'),
    ], helper: '12% and 28% are for bills before 22 September 2025.'),
    const InputField.percent(
      'rate',
      'Your rate',
      '3',
      helper: 'For example, 3% on gold jewellery.',
      shownWhen: {
        'slab': {_custom},
      },
    ),
    const InputField.choice('place', 'Seller and buyer are in', 'same', [
      InputOption('same', 'The same state'),
      InputOption('different', 'Different states'),
    ]),
  ];

  @override
  CalculationReport calculate(FormValues values, DateTime today) {
    final slab = values.choice('slab');
    final rate = slab == _custom ? values.number('rate') : dec(slab);
    final remove = values.choice('mode') == 'remove';
    final between = values.choice('place') == 'different';
    final result = const GstEngine().calculate(
      amount: values.number('amount'),
      rate: rate,
      amountIncludesTax: remove,
      betweenStates: between,
    );
    final ended = [
      for (final rule in repository.rates)
        if (rule.rate == rate && !rule.isCurrent) rule,
    ];
    final half = IndianFormat.percent(rate * dec('0.5'));
    return CalculationReport(
      headline: remove
          ? Figure(
              'Price before GST',
              IndianFormat.exactRupees(result.beforeTax),
            )
          : Figure('Price with GST', IndianFormat.exactRupees(result.total)),
      comment:
          'GST at ${IndianFormat.percent(rate)} is '
          '${IndianFormat.exactRupees(result.gst)}.',
      figures: [
        Figure('Before GST', IndianFormat.exactRupees(result.beforeTax)),
        if (between)
          Figure('IGST', IndianFormat.exactRupees(result.igst))
        else ...[
          Figure('CGST $half', IndianFormat.exactRupees(result.cgst)),
          Figure('SGST $half', IndianFormat.exactRupees(result.sgst)),
        ],
        Figure(
          'With GST',
          IndianFormat.exactRupees(result.total),
          isTotal: true,
        ),
      ],
      notes: const [
        'Tax is rounded to the paisa.',
        'You choose the rate: it depends on the item. Check the bill or the '
            'official rate list.',
        'Pan masala and tobacco stayed at 28% until 31 January 2026. '
            'Compensation cess on older bills is not included.',
      ],
      rules: RulesStamp(
        period: 'Main rates since 22 Sep 2025: 5%, 18% and 40%',
        source: repository.source,
        checked: IndianFormat.date(repository.checkedOn),
        warning: ended.isEmpty
            ? null
            : 'The ${IndianFormat.percent(rate)} rate ended for most goods '
                  'on ${IndianFormat.date(ended.first.to!)}.',
      ),
    );
  }
}
