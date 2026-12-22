import 'package:decimal/decimal.dart';

import '../../../core/money/invalid_input.dart';
import '../../../core/money/money_math.dart';
import 'loan.dart';

/// Loans repaid in equal monthly instalments, on a reducing balance.
///
///     EMI = P × r × (1 + r)^n ÷ ((1 + r)^n − 1),  r = yearly rate ÷ 12 ÷ 100
///
/// With no interest, EMI = P ÷ n. The EMI and each month's interest are
/// rounded to the paisa; the last instalment clears whatever is left.
class LoanEngine {
  const LoanEngine();

  static final maxRate = dec('60');

  Decimal emi(LoanTerms terms) {
    _check(terms);
    return _emi(terms.principal, terms.annualRate, terms.months);
  }

  LoanSchedule schedule(LoanTerms terms) =>
      withPrepayment(terms, Prepayment.none);

  LoanSchedule withPrepayment(LoanTerms terms, Prepayment extra) {
    _check(terms);
    checkRange('lumpSum', extra.lumpSum, max: terms.principal);
    checkRange('extraMonthly', extra.monthly);
    if (extra.lumpSum > zero &&
        (extra.lumpSumMonth < 1 || extra.lumpSumMonth > terms.months)) {
      throw const InvalidInput(
        'lumpSumMonth',
        'Choose a month before the loan ends',
      );
    }

    final monthlyRate = divide(terms.annualRate, dec('1200'));
    final firstEmi = _emi(terms.principal, terms.annualRate, terms.months);
    var emi = firstEmi;
    var balance = terms.principal;
    final instalments = <Instalment>[];

    for (var month = 1; balance > zero; month++) {
      final interest = Rounding.paise.apply(balance * monthlyRate);
      final isLast = month >= terms.months || balance + interest <= emi;
      final payment = isLast ? balance + interest : emi;
      balance -= payment - interest;

      var prepaid = smaller(extra.monthly, balance);
      balance -= prepaid;
      if (month == extra.lumpSumMonth && extra.lumpSum > zero) {
        final lump = smaller(extra.lumpSum, balance);
        balance -= lump;
        prepaid += lump;
        final left = terms.months - month;
        if (extra.effect == PrepaymentEffect.lowerEmi &&
            balance > zero &&
            left > 0) {
          emi = _emi(balance, terms.annualRate, left);
        }
      }
      instalments.add(
        Instalment(
          month: month,
          payment: payment,
          interest: interest,
          prepaid: prepaid,
          balance: balance,
        ),
      );
    }
    return LoanSchedule(
      principal: terms.principal,
      emi: firstEmi,
      finalEmi: emi,
      instalments: List.unmodifiable(instalments),
    );
  }

  static Decimal _emi(Decimal principal, Decimal annualRate, int months) {
    if (annualRate == zero) {
      return Rounding.paise.apply(divide(principal, Decimal.fromInt(months)));
    }
    final rate = divide(annualRate, dec('1200'));
    final growth = power(one + rate, months);
    return Rounding.paise.apply(
      divide(principal * rate * growth, growth - one),
    );
  }

  static void _check(LoanTerms terms) {
    checkRange('amount', terms.principal, min: one);
    checkRange('rate', terms.annualRate, max: maxRate);
    checkMonths('years', terms.months, max: 480);
  }
}
