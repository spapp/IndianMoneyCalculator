import '../../../core/format/indian_format.dart';
import '../../../core/money/invalid_input.dart';
import '../../../core/money/money_math.dart';
import '../../calculators/domain/entities/calculator_form.dart';
import '../../calculators/domain/entities/input_field.dart';
import '../../calculators/domain/entities/report.dart';
import '../../calculators/presentation/form_parts.dart';
import '../domain/loan.dart';
import '../domain/loan_engine.dart';
import 'loan_parts.dart';

class PrepaymentForm implements CalculatorForm {
  const PrepaymentForm();

  static final _fields = [
    const InputField.money(
      'amount',
      'Loan you still owe',
      '4000000',
      min: '1000',
      slider: SliderRange(100000, 20000000, 50000),
    ),
    const InputField.percent(
      'rate',
      'Interest rate a year',
      '8.5',
      max: '60',
      slider: SliderRange(5, 24, 0.05),
    ),
    ...termFields(years: '15', sliderMax: 30),
    const InputField.money(
      'lumpSum',
      'One-time extra payment',
      '300000',
      optional: true,
      slider: SliderRange(0, 2000000, 10000),
    ),
    const InputField.whole(
      'lumpSumMonth',
      'Paid with EMI number',
      '1',
      min: '1',
      max: '480',
      helper: '1 is your next EMI, 13 is a year later.',
    ),
    const InputField.money(
      'extraMonthly',
      'Extra with every EMI',
      '0',
      optional: true,
      slider: SliderRange(0, 100000, 500),
    ),
    const InputField.choice('effect', 'After the one-time payment', 'sooner', [
      InputOption('sooner', 'Keep EMI, finish sooner'),
      InputOption('lower', 'Lower the EMI'),
    ]),
  ];

  @override
  List<InputField> fields(DateTime today) => _fields;

  @override
  CalculationReport calculate(FormValues values, DateTime today) {
    const engine = LoanEngine();
    final terms = LoanTerms(
      principal: values.number('amount'),
      annualRate: values.number('rate'),
      months: termMonths(values),
    );
    final extra = Prepayment(
      lumpSum: values.number('lumpSum'),
      lumpSumMonth: values.whole('lumpSumMonth'),
      monthly: values.number('extraMonthly'),
      effect: values.choice('effect') == 'lower'
          ? PrepaymentEffect.lowerEmi
          : PrepaymentEffect.finishSooner,
    );
    if (extra.lumpSum == zero && extra.monthly == zero) {
      throw const InvalidInput('lumpSum', 'Enter an extra payment');
    }
    final before = engine.schedule(terms);
    final after = engine.withPrepayment(terms, extra);
    final saved = before.totalInterest - after.totalInterest;
    final sooner = before.months - after.months;
    return CalculationReport(
      headline: Figure('Interest saved', IndianFormat.rupees(saved)),
      comment: sooner > 0
          ? 'The loan ends ${IndianFormat.duration(sooner)} sooner.'
          : 'The EMI drops to ${IndianFormat.rupees(after.finalEmi)}.',
      figures: [
        Figure('EMI now', IndianFormat.rupees(before.emi)),
        if (after.finalEmi != before.emi)
          Figure('EMI after', IndianFormat.rupees(after.finalEmi)),
        Figure('Time left without extra', IndianFormat.duration(before.months)),
        Figure('Time left with extra', IndianFormat.duration(after.months)),
        Figure(
          'Interest without extra',
          IndianFormat.rupees(before.totalInterest),
        ),
        Figure(
          'Interest with extra',
          IndianFormat.rupees(after.totalInterest),
          isTotal: true,
        ),
      ],
      chart: SplitChart([
        rupeePart('Interest you still pay', after.totalInterest),
        rupeePart('Interest saved', saved),
      ]),
      tables: [scheduleTable(after)],
      notes: [
        'Check your loan agreement for prepayment charges. They are not '
            'included here.',
        ...loanNotes.take(3),
      ],
    );
  }
}
