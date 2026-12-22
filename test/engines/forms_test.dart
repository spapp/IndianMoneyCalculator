import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indian_money_calculator/core/format/indian_format.dart';
import 'package:indian_money_calculator/core/money/invalid_input.dart';
import 'package:indian_money_calculator/core/money/money_math.dart';
import 'package:indian_money_calculator/features/calculators/data/bundled_calculator_repository.dart';
import 'package:indian_money_calculator/features/calculators/domain/entities/calculator.dart';
import 'package:indian_money_calculator/features/calculators/domain/entities/calculator_form.dart';
import 'package:indian_money_calculator/features/calculators/domain/entities/input_field.dart';
import 'package:indian_money_calculator/features/calculators/domain/entities/report.dart';
import 'package:indian_money_calculator/features/calculators/domain/usecases/check_inputs.dart';
import 'package:indian_money_calculator/features/calculators/domain/usecases/write_summary.dart';
import 'package:indian_money_calculator/features/calculators/presentation/calculator_forms.dart';
import 'package:indian_money_calculator/features/investments/domain/cash_flow_text.dart';

final _today = DateTime(2026, 12, 22);

Map<String, String> _defaults(CalculatorForm form) => {
  for (final field in form.fields(_today)) field.key: field.initial,
};

CalculationReport _work(CalculatorForm form, [Map<String, String>? change]) =>
    form.calculate(FormValues({..._defaults(form), ...?change}), _today);

void main() {
  final forms = allCalculatorForms();
  final check = CheckInputs((field, limit) => '$limit');
  CalculatorForm form(CalculatorId id) => forms[id]!;

  test('every calculator is listed once and has a form', () {
    final listed = const BundledCalculatorRepository().getAll();
    expect(listed.map((c) => c.id).toSet().length, listed.length);
    for (final id in CalculatorId.values) {
      expect(listed.any((c) => c.id == id), isTrue, reason: id.slug);
      expect(forms.containsKey(id), isTrue, reason: id.slug);
    }
  });

  test('every calculator opens with a valid example and says what it '
      'assumes', () {
    forms.forEach((id, form) {
      expect(
        check(form.fields(_today), _defaults(form)).isEmpty,
        isTrue,
        reason: id.slug,
      );
      final report = _work(form);
      expect(report.headline.value.isEmpty, isFalse, reason: id.slug);
      expect(report.figures.isEmpty, isFalse, reason: id.slug);
      expect(report.notes.isEmpty, isFalse, reason: id.slug);
    });
  });

  test('every choice works', () {
    forms.forEach((id, form) {
      for (final field in form.fields(_today)) {
        for (final option in field.options) {
          final report = _work(form, {
            ...option.presets,
            field.key: option.value,
          });
          expect(
            report.headline.value.isEmpty,
            isFalse,
            reason: '${id.slug} ${field.key}=${option.value}',
          );
        }
      }
    });
  });

  test('the smallest and largest allowed values never break a calculator', () {
    forms.forEach((id, form) {
      for (final field in form.fields(_today).where((f) => f.isNumber)) {
        final slider = field.slider;
        for (final value in [
          field.min!,
          field.max!,
          if (slider != null) ...['${slider.min}', '${slider.max}'],
        ]) {
          try {
            _work(form, {field.key: value});
          } on InvalidInput {
            // Fine: a clear message. Any other error fails the test.
          }
        }
      }
    });
  });

  test('sliders stay inside what the box accepts', () {
    forms.forEach((id, form) {
      for (final field in form.fields(_today)) {
        final slider = field.slider;
        if (slider == null) continue;
        final reason = '${id.slug} ${field.key}';
        expect(dec('${slider.min}') >= dec(field.min!), isTrue, reason: reason);
        expect(dec('${slider.max}') <= dec(field.max!), isTrue, reason: reason);
      }
    });
  });

  test('typed values are checked with a plain message', () {
    final fields = form(CalculatorId.emi).fields(_today);
    String? message(String key, String value) =>
        check(fields, {..._defaults(form(CalculatorId.emi)), key: value})[key];
    expect(message('amount', ''), 'Enter a number');
    expect(message('amount', '.'), 'Enter a number');
    expect(message('amount', '999'), 'Enter 1000 or more');
    expect(message('rate', '61'), 'Enter 60 or less');
    expect(message('years', '2.5'), 'Enter a whole number');
    expect(message('months', ''), isNull);
    expect(message('rate', '8.55'), isNull);
  });

  test('known answers reach the screen', () {
    for (final (id, change, answer) in [
      (CalculatorId.emi, <String, String>{}, '₹43,391'),
      (CalculatorId.gst, {'amount': '1180', 'mode': 'remove'}, '₹1,000'),
      (CalculatorId.gst, {'slab': 'other', 'rate': '3'}, '₹1,030'),
      (CalculatorId.ppf, {'deposit': '150000'}, '₹40,68,209'),
      (CalculatorId.sukanya, {'deposit': '150000'}, '₹71,82,119'),
      (CalculatorId.nsc, {'amount': '10000'}, '₹14,490'),
      (CalculatorId.scss, {'amount': '3000000'}, '₹61,500'),
      (CalculatorId.incomeTax, {'salary': '1275000'}, '₹0'),
      (CalculatorId.incomeTax, {'salary': '2475000'}, '₹3,12,000'),
      (CalculatorId.cagr, <String, String>{}, '14.87%'),
      (CalculatorId.percentage, <String, String>{}, '450'),
      (CalculatorId.discount, {'extraPercent': '10'}, '₹1,799.28'),
      (CalculatorId.simpleInterest, <String, String>{}, '₹24,000'),
      (CalculatorId.compoundInterest, <String, String>{}, '₹25,971.20'),
      (CalculatorId.inHand, {'ctc': '1500000'}, '₹1,00,309'),
      (CalculatorId.section80c, <String, String>{}, '₹1,10,000'),
      (CalculatorId.hra, {'city': 'Bengaluru'}, '₹1,80,000'),
    ]) {
      expect(
        _work(form(id), change).headline.value,
        answer,
        reason: '${id.slug} $change',
      );
    }
  });

  test('Bengaluru counts at 50% this year but 40% last year', () {
    String limit(String year) => _work(form(CalculatorId.hra), {
      'city': 'Bengaluru',
      'year': year,
    }).figures[2].label;
    expect(limit('2026-27'), '50% of pay');
    expect(limit('2025-26'), '40% of pay');
  });

  test('deductions count only after the user says so', () {
    final tax = form(CalculatorId.incomeTax);
    final hidden = _work(tax, {'investments': '150000'});
    final shown = _work(tax, {'investments': '150000', 'deductions': 'yes'});
    expect(hidden.figures[1].value == shown.figures[1].value, isFalse);
    expect(hidden.figures[0].value, shown.figures[0].value);
  });

  test('rates past their quarter carry a warning', () {
    final ppf = form(CalculatorId.ppf);
    final values = FormValues(_defaults(ppf));
    expect(ppf.calculate(values, _today).rules!.warning, isNull);
    expect(
      ppf.calculate(values, DateTime(2027, 1, 2)).rules!.warning == null,
      isFalse,
    );
  });

  test('the shared text has the answer, the inputs and the disclaimer', () {
    final text = const WriteSummary()(
      title: 'EMI calculation',
      inputs: const [Figure('Loan amount', '₹50,00,000')],
      report: _work(form(CalculatorId.emi)),
    );
    expect(text.contains('Monthly EMI: ₹43,391'), isTrue);
    expect(text.contains('Loan amount: ₹50,00,000'), isTrue);
    expect(text.contains(WriteSummary.disclaimer), isTrue);
  });

  test('cash flows survive being saved; damaged ones are skipped', () {
    const saved = '2025-01-15:-50000;2026-01-15:60000.5';
    expect(CashFlowText.write(CashFlowText.read(saved)), saved);
    expect(CashFlowText.read('nonsense;2025-13:x;:'), isEmpty);
    expect(CashFlowText.read(''), isEmpty);
  });

  test('Indian number style', () {
    expect(IndianFormat.rupees(dec('12345678')), '₹1,23,45,678');
    expect(IndianFormat.rupees(dec('999.5')), '₹1,000');
    expect(IndianFormat.rupees(dec('-1500')), '−₹1,500');
    expect(IndianFormat.exactRupees(dec('1234.5')), '₹1,234.50');
    expect(IndianFormat.exactRupees(dec('1234.00')), '₹1,234');
    expect(IndianFormat.shortRupees(12500000), '₹1.25 crore');
    expect(IndianFormat.shortRupees(450000), '₹4.5 lakh');
    expect(IndianFormat.percent(dec('8.50')), '8.5%');
    expect(IndianFormat.percentOf(-0.001), '0%');
    expect(IndianFormat.duration(27), '2 years 3 months');
    expect(IndianFormat.duration(12), '1 year');
    expect(IndianFormat.date(DateTime(2026, 9, 5)), '5 Sep 2026');
    expect(
      IndianFormat.rupees(Decimal.parse('99999999999999999999')),
      '₹9,99,99,99,99,99,99,99,99,999',
    );
  });
}
