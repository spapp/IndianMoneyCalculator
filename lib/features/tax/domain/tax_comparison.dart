import 'package:decimal/decimal.dart';

import '../../../core/money/money_math.dart';
import 'tax_engine.dart';
import 'tax_rules.dart';

class TaxProfile {
  TaxProfile({
    required this.salary,
    required this.otherIncome,
    this.age = AgeGroup.below60,
    Decimal? hraExemption,
    Decimal? investments,
    Decimal? healthInsurance,
    Decimal? extraNps,
    Decimal? homeLoanInterest,
    Decimal? professionalTax,
    Decimal? otherDeductions,
  }) : hraExemption = hraExemption ?? zero,
       investments = investments ?? zero,
       healthInsurance = healthInsurance ?? zero,
       extraNps = extraNps ?? zero,
       homeLoanInterest = homeLoanInterest ?? zero,
       professionalTax = professionalTax ?? zero,
       otherDeductions = otherDeductions ?? zero;

  /// Salary or pension for the year, before any deduction.
  final Decimal salary;
  final Decimal otherIncome;
  final AgeGroup age;

  /// Everything below counts only in the old regime.
  final Decimal hraExemption;
  final Decimal investments;
  final Decimal healthInsurance;
  final Decimal extraNps;
  final Decimal homeLoanInterest;
  final Decimal professionalTax;
  final Decimal otherDeductions;
}

class RegimeOutcome {
  const RegimeOutcome({
    required this.standardDeduction,
    required this.otherDeductions,
    required this.tax,
  });

  final Decimal standardDeduction;
  final Decimal otherDeductions;
  final TaxResult tax;
}

class TaxComparison {
  const TaxComparison({required this.newRegime, required this.oldRegime});

  final RegimeOutcome newRegime;
  final RegimeOutcome oldRegime;

  /// Null when both cost the same.
  TaxRegime? get cheaper {
    final order = newRegime.tax.total.compareTo(oldRegime.tax.total);
    if (order == 0) return null;
    return order < 0 ? TaxRegime.newRegime : TaxRegime.oldRegime;
  }

  Decimal get saving => (newRegime.tax.total - oldRegime.tax.total).abs();
}

/// Works out the same person's tax under both regimes.
class CompareRegimes {
  const CompareRegimes();

  static const _engine = TaxEngine();

  TaxComparison call(TaxYearRules year, TaxProfile person) => TaxComparison(
    newRegime: outcome(year, person, TaxRegime.newRegime),
    oldRegime: outcome(year, person, TaxRegime.oldRegime),
  );

  RegimeOutcome outcome(
    TaxYearRules year,
    TaxProfile person,
    TaxRegime regime,
  ) {
    for (final (field, amount) in [
      ('salary', person.salary),
      ('otherIncome', person.otherIncome),
      ('hra', person.hraExemption),
      ('investments', person.investments),
      ('health', person.healthInsurance),
      ('nps', person.extraNps),
      ('homeLoan', person.homeLoanInterest),
      ('professionalTax', person.professionalTax),
      ('otherDeductions', person.otherDeductions),
    ]) {
      checkRange(field, amount);
    }

    // Exemptions and the standard deduction can't go past the salary itself.
    final isOld = regime == TaxRegime.oldRegime;
    var salary = person.salary;
    Decimal takeFromSalary(Decimal amount) {
      final taken = smaller(amount, salary);
      salary -= taken;
      return taken;
    }

    final limits = year.limits;
    final hra = isOld ? takeFromSalary(person.hraExemption) : zero;
    final standard = takeFromSalary(year.regimes[regime]!.standardDeduction);
    final professionalTax = isOld
        ? takeFromSalary(
            smaller(person.professionalTax, limits.professionalTax),
          )
        : zero;

    final beforeOthers = salary + person.otherIncome;
    final others = isOld
        ? smaller(
            beforeOthers,
            smaller(person.investments, limits.investments) +
                smaller(person.healthInsurance, limits.healthInsurance) +
                smaller(person.extraNps, limits.extraNps) +
                smaller(person.homeLoanInterest, limits.homeLoanInterest) +
                person.otherDeductions,
          )
        : zero;
    return RegimeOutcome(
      standardDeduction: standard,
      otherDeductions: hra + professionalTax + others,
      tax: _engine.calculate(
        year: year,
        regime: regime,
        taxableIncome: beforeOthers - others,
        age: person.age,
      ),
    );
  }
}
