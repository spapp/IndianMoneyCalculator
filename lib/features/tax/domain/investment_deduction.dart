import 'package:decimal/decimal.dart';

import '../../../core/money/money_math.dart';

class InvestmentDeduction {
  const InvestmentDeduction({required this.total, required this.limit});

  final Decimal total;
  final Decimal limit;

  Decimal get allowed => smaller(total, limit);
  Decimal get roomLeft => limit - allowed;
  Decimal get aboveLimit => total - allowed;

  /// Tax this deduction avoids when all of it falls in one slab.
  Decimal taxSaved({required Decimal slabRate, required Decimal cess}) {
    final tax = percentOf(allowed, slabRate);
    return Rounding.rupee.apply(tax + percentOf(tax, cess));
  }
}

/// Section 123 (earlier 80C): one shared yearly limit for many investments.
class AddUpInvestments {
  const AddUpInvestments();

  InvestmentDeduction call(Map<String, Decimal> amounts, Decimal limit) {
    amounts.forEach(checkRange);
    return InvestmentDeduction(
      total: amounts.values.fold(zero, (sum, amount) => sum + amount),
      limit: limit,
    );
  }
}
