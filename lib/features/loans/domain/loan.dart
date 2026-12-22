import 'package:decimal/decimal.dart';

class LoanTerms {
  const LoanTerms({
    required this.principal,
    required this.annualRate,
    required this.months,
  });

  final Decimal principal;

  /// Yearly rate in percent: 8.5 means 8.5%.
  final Decimal annualRate;
  final int months;
}

enum PrepaymentEffect { finishSooner, lowerEmi }

class Prepayment {
  const Prepayment({
    required this.lumpSum,
    required this.lumpSumMonth,
    required this.monthly,
    this.effect = PrepaymentEffect.finishSooner,
  });

  static final none = Prepayment(
    lumpSum: Decimal.zero,
    lumpSumMonth: 1,
    monthly: Decimal.zero,
  );

  final Decimal lumpSum;

  /// Paid together with this month's EMI, counting from 1.
  final int lumpSumMonth;

  /// Paid on top of every EMI.
  final Decimal monthly;
  final PrepaymentEffect effect;
}

class Instalment {
  const Instalment({
    required this.month,
    required this.payment,
    required this.interest,
    required this.prepaid,
    required this.balance,
  });

  final int month;
  final Decimal payment;
  final Decimal interest;
  final Decimal prepaid;
  final Decimal balance;

  Decimal get principal => payment - interest;
}

class LoanSchedule {
  LoanSchedule({
    required this.principal,
    required this.emi,
    required this.finalEmi,
    required this.instalments,
  });

  final Decimal principal;
  final Decimal emi;

  /// Differs from [emi] only when a prepayment lowered it.
  final Decimal finalEmi;
  final List<Instalment> instalments;

  int get months => instalments.length;

  late final Decimal totalInterest = instalments.fold(
    Decimal.zero,
    (sum, row) => sum + row.interest,
  );

  Decimal get totalPaid => principal + totalInterest;
}
