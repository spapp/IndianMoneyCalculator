import 'package:decimal/decimal.dart';

import '../../../core/money/invalid_input.dart';
import '../../../core/money/money_math.dart';
import 'tax_comparison.dart';
import 'tax_rules.dart';

class HraResult {
  const HraResult({
    required this.received,
    required this.rentAboveTenPercent,
    required this.salaryLimit,
    required this.salaryLimitPercent,
  });

  final Decimal received;
  final Decimal rentAboveTenPercent;
  final Decimal salaryLimit;
  final int salaryLimitPercent;

  Decimal get exempt =>
      smaller(received, smaller(rentAboveTenPercent, salaryLimit));
  Decimal get taxable => received - exempt;
}

/// Monthly provident fund wage limit.
class EpfRules {
  const EpfRules({
    required this.rate,
    required this.wageCeiling,
    required this.from,
    required this.source,
  });

  final Decimal rate;
  final Decimal wageCeiling;
  final DateTime from;
  final String source;
}

enum EpfBasis { fullBasic, wageCeiling, none }

class InHandResult {
  const InHandResult({
    required this.basic,
    required this.employerEpf,
    required this.gratuity,
    required this.gross,
    required this.employeeEpf,
    required this.professionalTax,
    required this.incomeTax,
  });

  /// All yearly.
  final Decimal basic;
  final Decimal employerEpf;
  final Decimal gratuity;
  final Decimal gross;
  final Decimal employeeEpf;
  final Decimal professionalTax;
  final Decimal incomeTax;

  Decimal get yearly => gross - employeeEpf - professionalTax - incomeTax;
  Decimal get monthly =>
      Rounding.rupee.apply(divide(yearly, Decimal.fromInt(12)));
}

class SalaryEngine {
  const SalaryEngine();

  /// The rent allowance that isn't taxed (old regime) is the least of: the
  /// allowance received; rent − 10% of salary; and 50% or 40% of salary,
  /// depending on the city. "Salary" is basic pay plus dearness allowance.
  /// All amounts are for the same period.
  HraResult hra({
    required Decimal salary,
    required Decimal received,
    required Decimal rent,
    required bool halfSalaryCity,
  }) {
    checkRange('basic', salary);
    checkRange('hra', received);
    checkRange('rent', rent);
    final percent = halfSalaryCity ? 50 : 40;
    return HraResult(
      received: received,
      rentAboveTenPercent: atLeastZero(rent - percentOf(salary, dec('10'))),
      salaryLimit: percentOf(salary, Decimal.fromInt(percent)),
      salaryLimitPercent: percent,
    );
  }

  /// Take-home pay from a yearly cost to company that includes the employer's
  /// provident fund share and gratuity (15 days' pay in 26 for each year).
  InHandResult inHand({
    required TaxYearRules year,
    required EpfRules epf,
    required TaxRegime regime,
    required Decimal ctc,
    required Decimal basicPercent,
    required EpfBasis epfBasis,
    required bool gratuityInCtc,
    required Decimal professionalTax,
  }) {
    checkRange('ctc', ctc);
    checkRange('basicPercent', basicPercent, max: hundred);
    checkRange(
      'professionalTax',
      professionalTax,
      max: year.limits.professionalTax,
    );
    final basic = percentOf(ctc, basicPercent);
    final ceiling = epf.wageCeiling * Decimal.fromInt(12);
    final epfWage = switch (epfBasis) {
      EpfBasis.fullBasic => basic,
      EpfBasis.wageCeiling => smaller(basic, ceiling),
      EpfBasis.none => zero,
    };
    final share = Rounding.rupee.apply(percentOf(epfWage, epf.rate));
    final gratuity = gratuityInCtc
        ? Rounding.rupee.apply(divide(basic * dec('15'), dec('26') * dec('12')))
        : zero;
    final gross = ctc - share - gratuity;
    if (gross - share < professionalTax) {
      throw const InvalidInput('ctc', 'Too low for these deductions');
    }
    final outcome = const CompareRegimes().outcome(
      year,
      TaxProfile(
        salary: gross,
        otherIncome: zero,
        investments: share,
        professionalTax: professionalTax,
      ),
      regime,
    );
    return InHandResult(
      basic: basic,
      employerEpf: share,
      gratuity: gratuity,
      gross: gross,
      employeeEpf: share,
      professionalTax: professionalTax,
      incomeTax: outcome.tax.total,
    );
  }
}
