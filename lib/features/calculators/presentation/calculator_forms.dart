import '../../everyday/data/bundled_gst_rates.dart';
import '../../everyday/presentation/gst_form.dart';
import '../../everyday/presentation/interest_forms.dart';
import '../../everyday/presentation/percentage_forms.dart';
import '../../investments/presentation/planning_forms.dart';
import '../../investments/presentation/return_forms.dart';
import '../../investments/presentation/sip_forms.dart';
import '../../loans/presentation/emi_form.dart';
import '../../loans/presentation/prepayment_form.dart';
import '../../savings/data/bundled_scheme_rules.dart';
import '../../savings/domain/scheme_rules.dart';
import '../../savings/presentation/deposit_forms.dart';
import '../../savings/presentation/scheme_forms.dart';
import '../../tax/data/bundled_tax_rules.dart';
import '../../tax/presentation/income_tax_form.dart';
import '../../tax/presentation/investment_deduction_form.dart';
import '../../tax/presentation/salary_forms.dart';
import '../domain/entities/calculator.dart';
import '../domain/entities/calculator_form.dart';

/// The one place that knows every calculator. A new one is added here and in
/// the list of calculators; a test fails if either is missing.
Map<CalculatorId, CalculatorForm> allCalculatorForms() {
  const schemes = BundledSchemeRules();
  const taxes = BundledTaxRules();
  return {
    CalculatorId.emi: const EmiForm(),
    CalculatorId.prepayment: const PrepaymentForm(),
    CalculatorId.sip: const SipForm(),
    CalculatorId.stepUpSip: const SipForm(stepsUp: true),
    CalculatorId.lumpsum: const LumpsumForm(),
    CalculatorId.cagr: const CagrForm(),
    CalculatorId.xirr: const XirrForm(),
    CalculatorId.inflation: const InflationForm(),
    CalculatorId.goal: const GoalForm(),
    CalculatorId.fixedDeposit: const FixedDepositForm(),
    CalculatorId.recurringDeposit: const RecurringDepositForm(),
    CalculatorId.ppf: const YearlySchemeForm(Scheme.ppf, schemes),
    CalculatorId.sukanya: const YearlySchemeForm(Scheme.sukanya, schemes),
    CalculatorId.nsc: const NscForm(schemes),
    CalculatorId.scss: const ScssForm(schemes),
    CalculatorId.incomeTax: const IncomeTaxForm(taxes),
    CalculatorId.hra: const HraForm(taxes),
    CalculatorId.inHand: InHandForm(taxes, currentEpfRules),
    CalculatorId.section80c: const InvestmentDeductionForm(taxes),
    CalculatorId.gst: const GstForm(BundledGstRates()),
    CalculatorId.discount: const DiscountForm(),
    CalculatorId.percentage: const PercentageForm(),
    CalculatorId.simpleInterest: const InterestForm(isCompound: false),
    CalculatorId.compoundInterest: const InterestForm(isCompound: true),
  };
}
