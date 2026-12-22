import '../../../core/format/indian_format.dart';
import '../../../core/money/interest.dart';
import '../../../core/money/money_math.dart';
import '../../calculators/domain/entities/calculator_form.dart';
import '../../calculators/domain/entities/input_field.dart';
import '../../calculators/domain/entities/report.dart';
import '../../calculators/presentation/form_parts.dart';

/// Simple or compound interest on one amount.
class InterestForm implements CalculatorForm {
  const InterestForm({required this.isCompound});

  final bool isCompound;

  @override
  List<InputField> fields(DateTime today) => [
    const InputField.money(
      'amount',
      'Amount',
      '100000',
      slider: SliderRange(1000, 5000000, 1000),
    ),
    const InputField.percent(
      'rate',
      'Interest rate a year',
      '8',
      slider: SliderRange(1, 36, 0.25),
    ),
    ...termFields(years: '3', maxYears: 49, sliderMax: 30),
    if (isCompound)
      InputField.choice('compounding', 'Interest is added', 'yearly', [
        for (final option in Compounding.values)
          InputOption(option.name, option.label),
      ]),
  ];

  @override
  CalculationReport calculate(FormValues values, DateTime today) {
    final amount = values.number('amount');
    final rate = values.number('rate');
    final months = termMonths(values);
    checkMonths('years', months);
    final simple = Rounding.paise.apply(simpleInterest(amount, rate, months));
    final interest = isCompound
        ? Rounding.paise.apply(
                compoundValue(
                  principal: amount,
                  annualRate: rate,
                  months: months,
                  compounding: Compounding.values.byName(
                    values.choice('compounding'),
                  ),
                ),
              ) -
              amount
        : simple;
    return CalculationReport(
      headline: Figure(
        'Interest over ${IndianFormat.duration(months)}',
        IndianFormat.exactRupees(interest),
      ),
      comment: isCompound
          ? '${IndianFormat.exactRupees(interest - simple)} more than '
                'simple interest.'
          : null,
      figures: [
        Figure('Amount', IndianFormat.exactRupees(amount)),
        Figure('Interest', IndianFormat.exactRupees(interest)),
        Figure(
          'Total',
          IndianFormat.exactRupees(amount + interest),
          isTotal: true,
        ),
      ],
      chart: SplitChart([
        rupeePart('Amount', amount),
        rupeePart('Interest', interest),
      ]),
      notes: [
        if (isCompound)
          'Interest earns interest each time it is added. Months left over '
              'after the last whole period earn simple interest.'
        else
          'Amount × rate × time. Interest does not earn interest.',
      ],
    );
  }
}
