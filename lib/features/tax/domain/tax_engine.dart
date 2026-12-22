import 'package:decimal/decimal.dart';

import '../../../core/money/money_math.dart';
import 'tax_rules.dart';

class SlabLine {
  const SlabLine({
    required this.from,
    required this.upTo,
    required this.rate,
    required this.income,
    required this.tax,
  });

  final Decimal from;
  final Decimal? upTo;
  final Decimal rate;

  /// The part of the income that falls in this slab.
  final Decimal income;
  final Decimal tax;
}

class TaxResult {
  const TaxResult({
    required this.taxableIncome,
    required this.lines,
    required this.slabTax,
    required this.rebate,
    required this.surcharge,
    required this.surchargeRelief,
    required this.cess,
    required this.total,
  });

  final Decimal taxableIncome;
  final List<SlabLine> lines;
  final Decimal slabTax;

  /// Includes the relief just above the rebate limit.
  final Decimal rebate;

  /// After [surchargeRelief].
  final Decimal surcharge;
  final Decimal surchargeRelief;
  final Decimal cess;

  /// Rounded to ₹10, as on a tax return.
  final Decimal total;
}

/// Income tax for a resident individual on income taxed at slab rates.
///
///     tax = slab tax − rebate + surcharge − marginal relief + cess
///
/// Capital gains, lottery wins and other income with its own rate are not
/// covered: they follow different rules and don't get the rebate.
class TaxEngine {
  const TaxEngine();

  TaxResult calculate({
    required TaxYearRules year,
    required TaxRegime regime,
    required Decimal taxableIncome,
    AgeGroup age = AgeGroup.below60,
  }) {
    checkRange('income', taxableIncome);
    final rules = year.regimes[regime]!;
    final slabs = rules.slabs[age]!;
    final income = Rounding.tenRupees.apply(taxableIncome);
    final lines = _lines(slabs, income);
    final slabTax = lines.fold(zero, (sum, line) => sum + line.tax);

    final rebate = _rebate(rules, income, slabTax);
    final afterRebate = slabTax - rebate;
    final (surcharge, relief) = _surcharge(rules, slabs, income, afterRebate);
    final cess = percentOf(afterRebate + surcharge, year.cess);
    return TaxResult(
      taxableIncome: income,
      lines: lines,
      slabTax: slabTax,
      rebate: rebate,
      surcharge: surcharge,
      surchargeRelief: relief,
      cess: cess,
      total: Rounding.tenRupees.apply(afterRebate + surcharge + cess),
    );
  }

  static List<SlabLine> _lines(List<TaxSlab> slabs, Decimal income) {
    var from = zero;
    return [
      for (final slab in slabs)
        () {
          final top = slab.upTo == null ? income : smaller(income, slab.upTo!);
          final inSlab = atLeastZero(top - from);
          final line = SlabLine(
            from: from,
            upTo: slab.upTo,
            rate: slab.rate,
            income: inSlab,
            tax: percentOf(inSlab, slab.rate),
          );
          from = slab.upTo ?? from;
          return line;
        }(),
    ];
  }

  static Decimal _slabTax(List<TaxSlab> slabs, Decimal income) =>
      _lines(slabs, income).fold(zero, (sum, line) => sum + line.tax);

  /// Up to the limit the tax is waived. Just above it, where the rules allow
  /// relief, the tax can't be more than the income above the limit.
  static Decimal _rebate(RegimeRules rules, Decimal income, Decimal tax) {
    if (income <= rules.rebateIncomeLimit) return smaller(tax, rules.maxRebate);
    if (!rules.rebateHasMarginalRelief) return zero;
    return atLeastZero(tax - (income - rules.rebateIncomeLimit));
  }

  /// Marginal relief: crossing a surcharge line can't cost more than the
  /// income earned above it.
  static (Decimal, Decimal) _surcharge(
    RegimeRules rules,
    List<TaxSlab> slabs,
    Decimal income,
    Decimal tax,
  ) {
    final bands = rules.surcharge;
    final index = bands.lastIndexWhere((band) => income > band.above);
    if (index < 0) return (zero, zero);
    final band = bands[index];
    final full = percentOf(tax, band.rate);

    final taxAtLine = _slabTax(slabs, band.above);
    final rateBelow = index == 0 ? zero : bands[index - 1].rate;
    final most =
        taxAtLine + percentOf(taxAtLine, rateBelow) + (income - band.above);
    final relief = atLeastZero(tax + full - most);
    return (full - relief, relief);
  }
}
