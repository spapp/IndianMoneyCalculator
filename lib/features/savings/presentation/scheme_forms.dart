import '../../../core/format/indian_format.dart';
import '../../calculators/domain/entities/calculator_form.dart';
import '../../calculators/domain/entities/input_field.dart';
import '../../calculators/domain/entities/report.dart';
import '../../calculators/presentation/form_parts.dart';
import '../domain/scheme_engine.dart';
import '../domain/scheme_rules.dart';
import 'scheme_parts.dart';

/// PPF and Sukanya Samriddhi: yearly deposits with yearly interest.
class YearlySchemeForm implements CalculatorForm {
  const YearlySchemeForm(this.scheme, this.repository);

  final Scheme scheme;
  final SchemeRulesRepository repository;

  @override
  List<InputField> fields(DateTime today) {
    final rules = repository.rulesFor(scheme);
    return [
      InputField.money(
        'deposit',
        'Deposited every year',
        '100000',
        min: '${rules.minDeposit}',
        max: '${rules.maxDeposit}',
        helper:
            'Between ${IndianFormat.rupees(rules.minDeposit)} and '
            '${IndianFormat.rupees(rules.maxDeposit!)} a year.',
        slider: SliderRange(500, rules.maxDeposit!.toDouble(), 500),
      ),
      const InputField.choice('timing', 'You deposit', 'yearly', [
        InputOption('yearly', 'Once, by 5 April'),
        InputOption('monthly', 'Every month, by the 5th'),
      ]),
      if (scheme == Scheme.ppf)
        const InputField.choice('extension', 'Keep it for', '0', [
          InputOption('0', '15 years'),
          InputOption('5', '20 years'),
          InputOption('10', '25 years'),
          InputOption('15', '30 years'),
        ], helper: 'After 15 years you can extend in blocks of five.'),
      schemeRateField(rules),
    ];
  }

  @override
  CalculationReport calculate(FormValues values, DateTime today) {
    final rules = repository.rulesFor(scheme);
    final result = const SchemeEngine().yearlyScheme(
      rules: rules,
      perYear: values.number('deposit'),
      annualRate: values.number('rate'),
      timing: values.choice('timing') == 'monthly'
          ? DepositTiming.everyMonth
          : DepositTiming.onceAYear,
      extraYears: scheme == Scheme.ppf ? values.whole('extension') : 0,
    );
    final isPpf = scheme == Scheme.ppf;
    return CalculationReport(
      headline: Figure(
        'Balance after ${result.points.length} years',
        IndianFormat.rupees(result.maturity),
      ),
      comment: isPpf
          ? null
          : 'Deposits stop after ${rules.depositYears} years; the money '
                'keeps earning until year ${rules.termYears}.',
      figures: [
        Figure('You deposit', IndianFormat.rupees(result.deposited)),
        Figure('Interest', IndianFormat.rupees(result.interest)),
        Figure('Balance', IndianFormat.rupees(result.maturity), isTotal: true),
      ],
      chart: growthChart(result.points),
      tables: [growthTable(result.points, value: 'Balance')],
      notes: [
        'The same rate is used for every year. The government reviews it every '
            'quarter, so the real total will differ.',
        'Interest is worked out every month on the balance after the 5th, and '
            'added once a year.',
        if (isPpf)
          'The 15 years start after the end of the financial year in which '
              'you open the account.'
        else
          'For a girl under 10 when the account is opened. Money can come out '
              'earlier for her education or marriage after 18, which is not '
              'worked out here.',
      ],
      rules: schemeStamp(rules, today),
    );
  }
}

class NscForm implements CalculatorForm {
  const NscForm(this.repository);

  final SchemeRulesRepository repository;

  @override
  List<InputField> fields(DateTime today) {
    final rules = repository.rulesFor(Scheme.nsc);
    return [
      InputField.money(
        'amount',
        'Invested once',
        '100000',
        min: '${rules.minDeposit}',
        slider: const SliderRange(1000, 2000000, 1000),
      ),
      schemeRateField(rules),
    ];
  }

  @override
  CalculationReport calculate(FormValues values, DateTime today) {
    final rules = repository.rulesFor(Scheme.nsc);
    final result = const SchemeEngine().certificate(
      rules: rules,
      amount: values.number('amount'),
      annualRate: values.number('rate'),
    );
    return CalculationReport(
      headline: Figure(
        'You get after ${rules.termYears} years',
        IndianFormat.rupees(result.maturity),
      ),
      figures: [
        Figure('You invest', IndianFormat.rupees(result.deposited)),
        Figure('Interest', IndianFormat.rupees(result.interest)),
        Figure(
          'Maturity amount',
          IndianFormat.rupees(result.maturity),
          isTotal: true,
        ),
      ],
      chart: growthChart(result.points, isOneTime: true),
      tables: [growthTable(result.points)],
      notes: const [
        'Interest is compounded yearly and paid at the end. The rate is fixed '
            'on the day you buy.',
        'The interest is taxable. That is not taken off here.',
      ],
      rules: schemeStamp(rules, today),
    );
  }
}

class ScssForm implements CalculatorForm {
  const ScssForm(this.repository);

  final SchemeRulesRepository repository;

  @override
  List<InputField> fields(DateTime today) {
    final rules = repository.rulesFor(Scheme.scss);
    return [
      InputField.money(
        'amount',
        'Deposit',
        '1500000',
        min: '${rules.minDeposit}',
        max: '${rules.maxDeposit}',
        helper: 'Up to ${IndianFormat.rupees(rules.maxDeposit!)} in all.',
        slider: SliderRange(1000, rules.maxDeposit!.toDouble(), 1000),
      ),
      schemeRateField(rules),
    ];
  }

  @override
  CalculationReport calculate(FormValues values, DateTime today) {
    final rules = repository.rulesFor(Scheme.scss);
    final amount = values.number('amount');
    final result = const SchemeEngine().quarterlyPayout(
      rules: rules,
      amount: amount,
      annualRate: values.number('rate'),
    );
    return CalculationReport(
      headline: Figure(
        'Paid to you every quarter',
        IndianFormat.rupees(result.perQuarter),
      ),
      comment:
          'Your deposit comes back in full after ${rules.termYears} years.',
      figures: [
        Figure('Deposit', IndianFormat.rupees(amount)),
        Figure(
          'Payouts',
          '${rules.termYears * 4} over ${rules.termYears} years',
        ),
        Figure(
          'Total interest',
          IndianFormat.rupees(result.total),
          isTotal: true,
        ),
      ],
      chart: SplitChart([
        rupeePart('Deposit', amount),
        rupeePart('Interest', result.total),
      ]),
      notes: const [
        'For people aged 60 or more. Some retired employees can join earlier.',
        'Interest is not compounded. The first payout is smaller if you open '
            'the account part-way through a quarter.',
        'The interest is taxable, and TDS may apply. That is not taken off '
            'here.',
      ],
      rules: schemeStamp(rules, today),
    );
  }
}
