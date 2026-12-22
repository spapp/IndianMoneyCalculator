import '../domain/entities/calculator.dart';
import '../domain/repositories/calculator_repository.dart';

/// Every calculator, featured ones first. No rates or slabs belong here: those
/// are dated rules and have their own files.
class BundledCalculatorRepository implements CalculatorRepository {
  const BundledCalculatorRepository();

  @override
  List<Calculator> getAll() => _calculators;

  static const _calculators = [
    Calculator(
      id: CalculatorId.emi,
      name: 'EMI',
      summary: 'Home, car and personal loans',
      category: CalculatorCategory.loans,
      keywords: ['house', 'vehicle', 'bike', 'interest', 'amortization'],
      isFeatured: true,
    ),
    Calculator(
      id: CalculatorId.sip,
      name: 'SIP',
      summary: 'Monthly mutual fund investing',
      category: CalculatorCategory.investments,
      keywords: ['systematic plan', 'returns', 'wealth'],
      isFeatured: true,
    ),
    Calculator(
      id: CalculatorId.fixedDeposit,
      name: 'Fixed deposit',
      summary: 'Bank FD maturity and interest',
      category: CalculatorCategory.savings,
      keywords: ['term deposit', 'fdr'],
      isFeatured: true,
    ),
    Calculator(
      id: CalculatorId.ppf,
      name: 'PPF',
      summary: '15-year Public Provident Fund',
      category: CalculatorCategory.savings,
      keywords: ['post office', 'retirement', 'tax saving'],
      isFeatured: true,
    ),
    Calculator(
      id: CalculatorId.gst,
      name: 'GST',
      summary: 'Add GST or take it out of a price',
      category: CalculatorCategory.everyday,
      keywords: ['goods services tax', 'invoice', 'inclusive', 'exclusive'],
      isFeatured: true,
    ),
    Calculator(
      id: CalculatorId.incomeTax,
      name: 'Income tax',
      summary: 'Old and new regime, side by side',
      category: CalculatorCategory.tax,
      keywords: ['slab', 'itr', '80c', '80d', '123', 'deduction', 'standard'],
      isFeatured: true,
    ),
    Calculator(
      id: CalculatorId.prepayment,
      name: 'Loan prepayment',
      summary: 'Interest and time saved by paying extra',
      category: CalculatorCategory.loans,
      keywords: ['part payment', 'foreclosure', 'emi', 'extra'],
    ),
    Calculator(
      id: CalculatorId.stepUpSip,
      name: 'Step-up SIP',
      summary: 'A SIP you raise every year',
      category: CalculatorCategory.investments,
      keywords: ['top-up', 'mutual fund', 'increase'],
    ),
    Calculator(
      id: CalculatorId.lumpsum,
      name: 'Lumpsum',
      summary: 'One investment, left to grow',
      category: CalculatorCategory.investments,
      keywords: ['one-time', 'mutual fund', 'returns'],
    ),
    Calculator(
      id: CalculatorId.goal,
      name: 'Investment goal',
      summary: 'What to invest to reach an amount',
      category: CalculatorCategory.investments,
      keywords: ['target', 'education', 'wedding', 'retirement', 'plan'],
    ),
    Calculator(
      id: CalculatorId.cagr,
      name: 'CAGR',
      summary: 'Yearly growth between two values',
      category: CalculatorCategory.investments,
      keywords: ['annual', 'return', 'compound'],
    ),
    Calculator(
      id: CalculatorId.xirr,
      name: 'XIRR',
      summary: 'Yearly return on dated investments',
      category: CalculatorCategory.investments,
      keywords: ['irr', 'return', 'cash flow', 'portfolio'],
    ),
    Calculator(
      id: CalculatorId.inflation,
      name: 'Inflation',
      summary: 'What things will cost later',
      category: CalculatorCategory.investments,
      keywords: ['price', 'future', 'cost', 'buying power'],
    ),
    Calculator(
      id: CalculatorId.recurringDeposit,
      name: 'Recurring deposit',
      summary: 'RD maturity on monthly deposits',
      category: CalculatorCategory.savings,
      keywords: ['rd', 'post office', 'bank'],
    ),
    Calculator(
      id: CalculatorId.sukanya,
      name: 'Sukanya Samriddhi',
      summary: 'SSY account for a daughter',
      category: CalculatorCategory.savings,
      keywords: ['ssy', 'ssa', 'girl', 'child', 'post office'],
    ),
    Calculator(
      id: CalculatorId.nsc,
      name: 'NSC',
      summary: '5-year National Savings Certificate',
      category: CalculatorCategory.savings,
      keywords: ['post office', 'tax saving'],
    ),
    Calculator(
      id: CalculatorId.scss,
      name: 'Senior citizen scheme',
      summary: 'SCSS quarterly payouts',
      category: CalculatorCategory.savings,
      keywords: ['retirement', 'pension', 'post office'],
    ),
    Calculator(
      id: CalculatorId.inHand,
      name: 'In-hand salary',
      summary: 'Monthly take-home from your CTC',
      category: CalculatorCategory.tax,
      keywords: ['take home', 'pf', 'epf', 'net', 'pay'],
    ),
    Calculator(
      id: CalculatorId.hra,
      name: 'HRA',
      summary: 'How much rent allowance isn’t taxed',
      category: CalculatorCategory.tax,
      keywords: ['house', 'exemption', 'old regime'],
    ),
    Calculator(
      id: CalculatorId.section80c,
      name: '80C deduction',
      summary: 'Section 123: use the full yearly limit',
      category: CalculatorCategory.tax,
      keywords: ['elss', 'ppf', 'insurance', 'investment', 'tax saving'],
    ),
    Calculator(
      id: CalculatorId.discount,
      name: 'Discount',
      summary: 'Sale price and what you save',
      category: CalculatorCategory.everyday,
      keywords: ['offer', 'off', 'shopping'],
    ),
    Calculator(
      id: CalculatorId.percentage,
      name: 'Percentage',
      summary: 'Percent of, share, rise and fall',
      category: CalculatorCategory.everyday,
      keywords: ['increase', 'decrease', 'marks'],
    ),
    Calculator(
      id: CalculatorId.simpleInterest,
      name: 'Simple interest',
      summary: 'Interest on the first amount only',
      category: CalculatorCategory.everyday,
      keywords: ['loan', 'si'],
    ),
    Calculator(
      id: CalculatorId.compoundInterest,
      name: 'Compound interest',
      summary: 'Interest that earns interest',
      category: CalculatorCategory.everyday,
      keywords: ['ci', 'growth'],
    ),
  ];
}
