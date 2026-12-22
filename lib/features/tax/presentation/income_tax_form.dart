import '../../../core/format/indian_format.dart';
import '../../calculators/domain/entities/calculator_form.dart';
import '../../calculators/domain/entities/input_field.dart';
import '../../calculators/domain/entities/report.dart';
import '../domain/tax_comparison.dart';
import '../domain/tax_rules.dart';
import 'tax_parts.dart';

/// Old and new regime side by side.
class IncomeTaxForm implements CalculatorForm {
  const IncomeTaxForm(this.rules);

  final TaxRulesRepository rules;

  @override
  List<InputField> fields(DateTime today) {
    final limits = rules.years.first.limits;
    InputField deduction(String key, String label, String? helper) =>
        InputField.money(
          key,
          label,
          '0',
          optional: true,
          helper: helper,
          shownWhen: const {
            'deductions': {'yes'},
          },
        );
    return [
      taxYearField(rules, today),
      const InputField.money(
        'salary',
        'Salary or pension a year',
        '1500000',
        optional: true,
        helper: 'Before any deduction.',
        slider: SliderRange(0, 6000000, 10000),
      ),
      const InputField.money(
        'otherIncome',
        'Other income',
        '0',
        optional: true,
        helper: 'Interest, rent and so on. Not capital gains or lottery wins.',
      ),
      const InputField.choice('age', 'Your age', 'below60', [
        InputOption('below60', 'Below 60'),
        InputOption('from60', '60 to 79'),
        InputOption('from80', '80 or more'),
      ]),
      const InputField.choice(
        'deductions',
        'Do you claim deductions?',
        'no',
        [InputOption('no', 'No'), InputOption('yes', 'Yes')],
        helper:
            'Rent, investments, insurance or a home loan. They count only '
            'in the old regime.',
      ),
      deduction(
        'investments',
        'PF, PPF, ELSS, life insurance (80C)',
        'Counts up to ${IndianFormat.rupees(limits.investments)}.',
      ),
      deduction(
        'health',
        'Health insurance (80D)',
        '₹25,000 for your family and ₹25,000 for parents. ₹50,000 where a '
            'senior citizen is covered.',
      ),
      deduction(
        'homeLoan',
        'Home loan interest',
        'Home you live in: up to '
            '${IndianFormat.rupees(limits.homeLoanInterest)}.',
      ),
      deduction(
        'nps',
        'Your own extra NPS',
        'Counts up to ${IndianFormat.rupees(limits.extraNps)}.',
      ),
      deduction(
        'hra',
        'Rent allowance that isn’t taxed',
        'Work it out with the HRA calculator.',
      ),
      deduction(
        'professionalTax',
        'Professional tax',
        'Up to ${IndianFormat.rupees(limits.professionalTax)}.',
      ),
      deduction('otherDeductions', 'Other deductions', null),
    ];
  }

  @override
  CalculationReport calculate(FormValues values, DateTime today) {
    final year = rules.byId(values.choice('year'));
    final claims = values.isYes('deductions');
    final person = TaxProfile(
      salary: values.number('salary'),
      otherIncome: values.number('otherIncome'),
      age: AgeGroup.values.byName(values.choice('age')),
      hraExemption: claims ? values.number('hra') : null,
      investments: claims ? values.number('investments') : null,
      healthInsurance: claims ? values.number('health') : null,
      extraNps: claims ? values.number('nps') : null,
      homeLoanInterest: claims ? values.number('homeLoan') : null,
      professionalTax: claims ? values.number('professionalTax') : null,
      otherDeductions: claims ? values.number('otherDeductions') : null,
    );
    final result = const CompareRegimes()(year, person);
    final best = result.cheaper ?? TaxRegime.newRegime;
    final lower = best == TaxRegime.newRegime
        ? result.newRegime
        : result.oldRegime;
    return CalculationReport(
      headline: Figure(
        'Tax for the year, ${regimeName(best).toLowerCase()}',
        IndianFormat.rupees(lower.tax.total),
      ),
      comment: result.cheaper == null
          ? 'Both regimes cost you the same.'
          : 'The ${regimeName(best).toLowerCase()} saves you '
                '${IndianFormat.rupees(result.saving)}.',
      figures: [
        Figure(
          'New regime tax',
          IndianFormat.rupees(result.newRegime.tax.total),
        ),
        Figure(
          'Old regime tax',
          IndianFormat.rupees(result.oldRegime.tax.total),
        ),
        Figure('Difference', IndianFormat.rupees(result.saving), isTotal: true),
      ],
      tables: [
        _steps(result),
        slabTable(TaxRegime.newRegime, result.newRegime.tax),
        slabTable(TaxRegime.oldRegime, result.oldRegime.tax),
      ],
      notes: [
        'For a person resident in India, on income taxed at slab rates. '
            'Capital gains, lottery wins and business rules are not covered.',
        'The standard deduction is taken off salary or pension only. The '
            'rebate (${year.sections.rebate}) and marginal relief are '
            'included.',
        'Deduction limits: ${year.sections.investments}; '
            '${year.sections.healthInsurance}; ${year.sections.extraNps}.',
        'The new regime is the default. You have to choose the old one.',
      ],
      rules: taxStamp(year, today),
    );
  }

  static ReportTable _steps(TaxComparison result) {
    final fresh = result.newRegime;
    final old = result.oldRegime;
    ReportRow row(String label, String Function(RegimeOutcome) pick) =>
        ReportRow([label, pick(fresh), pick(old)]);
    return ReportTable(
      title: 'How the tax is worked out',
      columns: const ['', 'New', 'Old'],
      rows: [
        row(
          'Standard deduction',
          (r) => IndianFormat.rupees(r.standardDeduction),
        ),
        row('Other deductions', (r) => IndianFormat.rupees(r.otherDeductions)),
        row('Taxable income', (r) => IndianFormat.rupees(r.tax.taxableIncome)),
        row('Tax on slabs', (r) => IndianFormat.rupees(r.tax.slabTax)),
        row('Rebate and relief', (r) => IndianFormat.rupees(r.tax.rebate)),
        row('Surcharge', (r) => IndianFormat.rupees(r.tax.surcharge)),
        row(
          'Health and education cess',
          (r) => IndianFormat.rupees(r.tax.cess),
        ),
        row('Tax to pay', (r) => IndianFormat.rupees(r.tax.total)),
      ],
    );
  }
}
