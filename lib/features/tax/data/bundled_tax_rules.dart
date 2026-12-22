import '../../../core/money/money_math.dart';
import '../domain/salary_engine.dart';
import '../domain/tax_rules.dart';

/// Income tax rules by year. To add a year, add an entry at the top of
/// [years] with its own dates and source; never edit a past year's numbers.
class BundledTaxRules implements TaxRulesRepository {
  const BundledTaxRules();

  static final _checked = DateTime(2026, 12, 22);

  static final _newSlabs = [
    TaxSlab(dec('400000'), zero),
    TaxSlab(dec('800000'), dec('5')),
    TaxSlab(dec('1200000'), dec('10')),
    TaxSlab(dec('1600000'), dec('15')),
    TaxSlab(dec('2000000'), dec('20')),
    TaxSlab(dec('2400000'), dec('25')),
    TaxSlab(null, dec('30')),
  ];

  static List<TaxSlab> _oldSlabs(String freeUpTo) => [
    TaxSlab(dec(freeUpTo), zero),
    if (freeUpTo != '500000') TaxSlab(dec('500000'), dec('5')),
    TaxSlab(dec('1000000'), dec('20')),
    TaxSlab(null, dec('30')),
  ];

  /// The same for both years below: Budget 2026 left these unchanged.
  static final _regimes = {
    TaxRegime.newRegime: RegimeRules(
      slabs: {for (final age in AgeGroup.values) age: _newSlabs},
      standardDeduction: dec('75000'),
      rebateIncomeLimit: dec('1200000'),
      maxRebate: dec('60000'),
      rebateHasMarginalRelief: true,
      surcharge: [
        SurchargeBand(dec('5000000'), dec('10')),
        SurchargeBand(dec('10000000'), dec('15')),
        SurchargeBand(dec('20000000'), dec('25')),
      ],
    ),
    TaxRegime.oldRegime: RegimeRules(
      slabs: {
        AgeGroup.below60: _oldSlabs('250000'),
        AgeGroup.from60: _oldSlabs('300000'),
        AgeGroup.from80: _oldSlabs('500000'),
      },
      standardDeduction: dec('50000'),
      rebateIncomeLimit: dec('500000'),
      maxRebate: dec('12500'),
      rebateHasMarginalRelief: false,
      surcharge: [
        SurchargeBand(dec('5000000'), dec('10')),
        SurchargeBand(dec('10000000'), dec('15')),
        SurchargeBand(dec('20000000'), dec('25')),
        SurchargeBand(dec('50000000'), dec('37')),
      ],
    ),
  };

  static final _limits = DeductionLimits(
    investments: dec('150000'),
    healthInsurance: dec('100000'),
    extraNps: dec('50000'),
    homeLoanInterest: dec('200000'),
    professionalTax: dec('2500'),
  );

  static const _fourCities = ['Delhi', 'Mumbai', 'Kolkata', 'Chennai'];

  static final _years = [
    TaxYearRules(
      id: '2026-27',
      label: 'Tax year 2026-27',
      from: DateTime(2026, 4),
      to: DateTime(2027, 3, 31),
      regimes: _regimes,
      cess: dec('4'),
      limits: _limits,
      sections: const SectionNames(
        investments: 'Section 123, earlier 80C',
        healthInsurance: 'Section 126, earlier 80D',
        extraNps: 'Section 124, earlier 80CCD(1B)',
        rebate: 'Section 156, earlier 87A',
      ),
      hraHalfSalaryCities: const [
        ..._fourCities,
        'Bengaluru',
        'Hyderabad',
        'Pune',
        'Ahmedabad',
      ],
      source: 'Income-tax Act, 2025, Finance Act, 2026 and Rule 279',
      checkedOn: _checked,
    ),
    TaxYearRules(
      id: '2025-26',
      label: 'Financial year 2025-26',
      from: DateTime(2025, 4),
      to: DateTime(2026, 3, 31),
      regimes: _regimes,
      cess: dec('4'),
      limits: _limits,
      sections: const SectionNames(
        investments: 'Section 80C',
        healthInsurance: 'Section 80D',
        extraNps: 'Section 80CCD(1B)',
        rebate: 'Section 87A',
      ),
      hraHalfSalaryCities: _fourCities,
      source: 'Income-tax Act, 1961 and Finance Act, 2025',
      checkedOn: _checked,
    ),
  ];

  @override
  List<TaxYearRules> get years => _years;

  @override
  TaxYearRules byId(String id) =>
      _years.firstWhere((year) => year.id == id, orElse: () => _years.first);
}

/// The wage limit rose from ₹15,000 to ₹25,000 on 17 September 2026.
final currentEpfRules = EpfRules(
  rate: dec('12'),
  wageCeiling: dec('25000'),
  from: DateTime(2026, 9, 17),
  source: 'Ministry of Labour and Employment, S.O. 5109(E)',
);
