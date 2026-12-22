import '../../../core/format/indian_format.dart';
import '../../../core/money/money_math.dart';
import '../../calculators/domain/entities/calculator_form.dart';
import '../../calculators/domain/entities/input_field.dart';
import '../../calculators/domain/entities/report.dart';
import '../../calculators/presentation/form_parts.dart';
import '../domain/salary_engine.dart';
import '../domain/tax_rules.dart';
import 'tax_parts.dart';

class HraForm implements CalculatorForm {
  const HraForm(this.rules);

  final TaxRulesRepository rules;

  static const _otherCity = 'other';

  @override
  List<InputField> fields(DateTime today) => [
    taxYearField(rules, today),
    const InputField.money(
      'basic',
      'Basic pay and DA a month',
      '50000',
      slider: SliderRange(5000, 500000, 1000),
    ),
    const InputField.money(
      'hra',
      'Rent allowance (HRA) a month',
      '25000',
      optional: true,
      slider: SliderRange(0, 250000, 500),
    ),
    const InputField.money(
      'rent',
      'Rent you pay a month',
      '20000',
      optional: true,
      slider: SliderRange(0, 250000, 500),
    ),
    InputField.choice('city', 'City you rent in', _otherCity, [
      for (final city in rules.years.first.hraHalfSalaryCities)
        InputOption(city, city),
      const InputOption(_otherCity, 'Anywhere else'),
    ]),
  ];

  @override
  CalculationReport calculate(FormValues values, DateTime today) {
    final year = rules.byId(values.choice('year'));
    final city = values.choice('city');
    final twelve = dec('12');
    final result = const SalaryEngine().hra(
      salary: values.number('basic') * twelve,
      received: values.number('hra') * twelve,
      rent: values.number('rent') * twelve,
      halfSalaryCity: year.hraHalfSalaryCities.contains(city),
    );
    return CalculationReport(
      headline: Figure(
        'Not taxed, for the year',
        IndianFormat.rupees(result.exempt),
      ),
      comment:
          'Only in the old regime. In the new regime all of your HRA is taxed.',
      figures: [
        Figure('HRA you receive', IndianFormat.rupees(result.received)),
        Figure(
          'Rent minus 10% of pay',
          IndianFormat.rupees(result.rentAboveTenPercent),
        ),
        Figure(
          '${result.salaryLimitPercent}% of pay',
          IndianFormat.rupees(result.salaryLimit),
        ),
        Figure('Least of the three', IndianFormat.rupees(result.exempt)),
        Figure(
          'HRA that is taxed',
          IndianFormat.rupees(result.taxable),
          isTotal: true,
        ),
      ],
      chart: SplitChart([
        rupeePart('Not taxed', result.exempt),
        rupeePart('Taxed', result.taxable),
      ]),
      notes: [
        'Pay, allowance and rent stay the same all year. If they changed, work '
            'out each part of the year separately.',
        '50% of pay applies in ${year.hraHalfSalaryCities.join(', ')}; 40% '
            'everywhere else.',
        'Your employer will ask for rent receipts, and the landlord’s PAN for '
            'higher rents.',
      ],
      rules: taxStamp(year, today),
    );
  }
}

class InHandForm implements CalculatorForm {
  const InHandForm(this.rules, this.epf);

  final TaxRulesRepository rules;
  final EpfRules epf;

  @override
  List<InputField> fields(DateTime today) => [
    const InputField.money(
      'ctc',
      'Cost to company (CTC) a year',
      '1200000',
      min: '10000',
      slider: SliderRange(100000, 6000000, 10000),
    ),
    const InputField.percent(
      'basicPercent',
      'Basic pay, as part of CTC',
      '50',
      min: '1',
      slider: SliderRange(20, 100, 1),
    ),
    InputField.choice('epf', 'Provident fund (PF)', 'fullBasic', [
      const InputOption('fullBasic', '12% of basic'),
      InputOption(
        'wageCeiling',
        '12% of up to ${IndianFormat.rupees(epf.wageCeiling)} a month',
      ),
      const InputOption('none', 'No PF'),
    ]),
    const InputField.choice(
      'gratuity',
      'Is gratuity part of your CTC?',
      'yes',
      [InputOption('yes', 'Yes'), InputOption('no', 'No')],
    ),
    const InputField.money(
      'professionalTax',
      'Professional tax a year',
      '2400',
      max: '2500',
      optional: true,
      helper: 'Set by your state. Some states have none.',
    ),
    const InputField.choice('regime', 'Tax regime', 'newRegime', [
      InputOption('newRegime', 'New'),
      InputOption('oldRegime', 'Old'),
    ]),
  ];

  @override
  CalculationReport calculate(FormValues values, DateTime today) {
    final year = currentTaxYear(rules, today);
    final ctc = values.number('ctc');
    final result = const SalaryEngine().inHand(
      year: year,
      epf: epf,
      regime: TaxRegime.values.byName(values.choice('regime')),
      ctc: ctc,
      basicPercent: values.number('basicPercent'),
      epfBasis: EpfBasis.values.byName(values.choice('epf')),
      gratuityInCtc: values.isYes('gratuity'),
      professionalTax: values.number('professionalTax'),
    );
    final deductions = ctc - result.yearly;
    return CalculationReport(
      headline: Figure(
        'In hand every month',
        IndianFormat.rupees(result.monthly),
      ),
      comment: '${IndianFormat.rupees(result.yearly)} a year.',
      figures: [
        Figure('CTC', IndianFormat.rupees(ctc)),
        Figure('Employer’s PF', IndianFormat.rupees(result.employerEpf)),
        Figure('Gratuity', IndianFormat.rupees(result.gratuity)),
        Figure('Gross salary', IndianFormat.rupees(result.gross)),
        Figure('Your PF', IndianFormat.rupees(result.employeeEpf)),
        Figure('Professional tax', IndianFormat.rupees(result.professionalTax)),
        Figure('Income tax', IndianFormat.rupees(result.incomeTax)),
        Figure(
          'In hand for the year',
          IndianFormat.rupees(result.yearly),
          isTotal: true,
        ),
      ],
      chart: SplitChart([
        rupeePart('In hand', result.yearly),
        rupeePart('Tax', result.incomeTax + result.professionalTax),
        rupeePart(
          'PF and gratuity',
          deductions - result.incomeTax - result.professionalTax,
        ),
      ]),
      notes: [
        'The whole package is paid evenly over 12 months. Yearly bonuses, '
            'joining bonuses and shares are not separated.',
        'PF is 12% of basic from you and the same from your employer. The PF '
            'wage limit is ${IndianFormat.rupees(epf.wageCeiling)} a month '
            'since ${IndianFormat.date(epf.from)}.',
        'In the old regime only your PF and professional tax are deducted. '
            'Use the income tax calculator for other deductions.',
        'Insurance, meal cards and loan recoveries are not included.',
      ],
      rules: taxStamp(year, today),
    );
  }
}
