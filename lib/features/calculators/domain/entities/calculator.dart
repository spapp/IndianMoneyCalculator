enum CalculatorCategory {
  loans('Loans'),
  investments('Investments'),
  savings('Savings'),
  tax('Tax and salary'),
  everyday('GST and daily');

  const CalculatorCategory(this.label);

  final String label;
}

/// [slug] is stored on the phone and used in links. Never change one.
enum CalculatorId {
  emi('emi'),
  sip('sip'),
  fixedDeposit('fd'),
  ppf('ppf'),
  gst('gst'),
  incomeTax('income-tax'),
  prepayment('prepayment'),
  stepUpSip('step-up-sip'),
  lumpsum('lumpsum'),
  cagr('cagr'),
  xirr('xirr'),
  inflation('inflation'),
  goal('goal'),
  recurringDeposit('rd'),
  sukanya('ssy'),
  nsc('nsc'),
  scss('scss'),
  hra('hra'),
  inHand('in-hand-salary'),
  section80c('80c'),
  discount('discount'),
  percentage('percentage'),
  simpleInterest('simple-interest'),
  compoundInterest('compound-interest');

  const CalculatorId(this.slug);

  final String slug;

  static CalculatorId? fromSlug(String slug) {
    for (final id in values) {
      if (id.slug == slug) return id;
    }
    return null;
  }
}

class Calculator {
  const Calculator({
    required this.id,
    required this.name,
    required this.summary,
    required this.category,
    required this.keywords,
    this.isFeatured = false,
  });

  final CalculatorId id;
  final String name;
  final String summary;
  final CalculatorCategory category;

  /// Other words people search for.
  final List<String> keywords;

  /// Gets a large card on the dashboard.
  final bool isFeatured;
}
