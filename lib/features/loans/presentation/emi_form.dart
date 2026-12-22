import '../../../core/format/indian_format.dart';
import '../../calculators/domain/entities/calculator_form.dart';
import '../../calculators/domain/entities/input_field.dart';
import '../../calculators/domain/entities/report.dart';
import '../../calculators/presentation/form_parts.dart';
import '../domain/loan.dart';
import '../domain/loan_engine.dart';
import 'loan_parts.dart';

class EmiForm implements CalculatorForm {
  const EmiForm();

  static final _fields = [
    const InputField.choice('loan', 'Kind of loan', 'home', [
      InputOption(
        'home',
        'Home',
        presets: {
          'amount': '5000000',
          'rate': '8.5',
          'years': '20',
          'months': '0',
        },
      ),
      InputOption(
        'car',
        'Car',
        presets: {
          'amount': '800000',
          'rate': '9.5',
          'years': '5',
          'months': '0',
        },
      ),
      InputOption(
        'personal',
        'Personal',
        presets: {
          'amount': '300000',
          'rate': '12',
          'years': '3',
          'months': '0',
        },
      ),
    ], helper: 'Fills in example amounts. Change them to match your loan.'),
    const InputField.money(
      'amount',
      'Loan amount',
      '5000000',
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
    ...termFields(years: '20', sliderMax: 30),
  ];

  @override
  List<InputField> fields(DateTime today) => _fields;

  @override
  CalculationReport calculate(FormValues values, DateTime today) {
    final schedule = const LoanEngine().schedule(
      LoanTerms(
        principal: values.number('amount'),
        annualRate: values.number('rate'),
        months: termMonths(values),
      ),
    );
    return CalculationReport(
      headline: Figure('Monthly EMI', IndianFormat.rupees(schedule.emi)),
      comment:
          'Over ${IndianFormat.duration(schedule.months)} you pay '
          '${IndianFormat.shortRupees(schedule.totalInterest.toDouble())} '
          'in interest.',
      figures: [
        Figure('Loan amount', IndianFormat.rupees(schedule.principal)),
        Figure('Total interest', IndianFormat.rupees(schedule.totalInterest)),
        Figure(
          'Total repayment',
          IndianFormat.rupees(schedule.totalPaid),
          isTotal: true,
        ),
      ],
      chart: SplitChart([
        rupeePart('Loan amount', schedule.principal),
        rupeePart('Interest', schedule.totalInterest),
      ]),
      tables: [scheduleTable(schedule)],
      notes: loanNotes,
    );
  }
}
