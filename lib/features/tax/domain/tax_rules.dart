import 'package:decimal/decimal.dart';

enum TaxRegime { newRegime, oldRegime }

enum AgeGroup { below60, from60, from80 }

/// [rate] percent on income above the slab before it, up to [upTo].
/// The last slab has no upper limit.
class TaxSlab {
  const TaxSlab(this.upTo, this.rate);

  final Decimal? upTo;
  final Decimal rate;
}

/// Surcharge of [rate] percent of the tax when income is more than [above].
class SurchargeBand {
  const SurchargeBand(this.above, this.rate);

  final Decimal above;
  final Decimal rate;
}

class RegimeRules {
  const RegimeRules({
    required this.slabs,
    required this.standardDeduction,
    required this.rebateIncomeLimit,
    required this.maxRebate,
    required this.rebateHasMarginalRelief,
    required this.surcharge,
  });

  final Map<AgeGroup, List<TaxSlab>> slabs;
  final Decimal standardDeduction;

  /// No tax up to this income, as long as the tax isn't above [maxRebate].
  final Decimal rebateIncomeLimit;
  final Decimal maxRebate;
  final bool rebateHasMarginalRelief;

  /// Lowest band first.
  final List<SurchargeBand> surcharge;
}

/// Most a person can deduct in the old regime.
class DeductionLimits {
  const DeductionLimits({
    required this.investments,
    required this.healthInsurance,
    required this.extraNps,
    required this.homeLoanInterest,
    required this.professionalTax,
  });

  final Decimal investments;
  final Decimal healthInsurance;
  final Decimal extraNps;
  final Decimal homeLoanInterest;
  final Decimal professionalTax;
}

/// The law's own numbers for things people know by name.
class SectionNames {
  const SectionNames({
    required this.investments,
    required this.healthInsurance,
    required this.extraNps,
    required this.rebate,
  });

  final String investments;
  final String healthInsurance;
  final String extraNps;
  final String rebate;
}

/// Everything that depends on the year. Slabs never appear without one.
class TaxYearRules {
  const TaxYearRules({
    required this.id,
    required this.label,
    required this.from,
    required this.to,
    required this.regimes,
    required this.cess,
    required this.limits,
    required this.sections,
    required this.hraHalfSalaryCities,
    required this.source,
    required this.checkedOn,
  });

  final String id;
  final String label;
  final DateTime from;
  final DateTime to;
  final Map<TaxRegime, RegimeRules> regimes;
  final Decimal cess;
  final DeductionLimits limits;
  final SectionNames sections;

  /// Cities where the rent allowance limit is 50% of salary, not 40%.
  final List<String> hraHalfSalaryCities;
  final String source;
  final DateTime checkedOn;
}

abstract interface class TaxRulesRepository {
  /// Newest first.
  List<TaxYearRules> get years;

  TaxYearRules byId(String id);
}
