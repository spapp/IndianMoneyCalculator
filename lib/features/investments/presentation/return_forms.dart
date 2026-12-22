import '../../../core/format/indian_format.dart';
import '../../../core/money/money_math.dart';
import '../../calculators/domain/entities/calculator_form.dart';
import '../../calculators/domain/entities/input_field.dart';
import '../../calculators/domain/entities/report.dart';
import '../../calculators/presentation/form_parts.dart';
import '../domain/cash_flow_text.dart';
import '../domain/return_rates.dart';

class CagrForm implements CalculatorForm {
  const CagrForm();

  static final _fields = [
    const InputField.money(
      'start',
      'Value at the start',
      '100000',
      slider: SliderRange(1000, 5000000, 1000),
    ),
    const InputField.money(
      'end',
      'Value at the end',
      '200000',
      min: '0',
      slider: SliderRange(1000, 10000000, 1000),
    ),
    ...termFields(years: '5', maxYears: 49, sliderMax: 30),
  ];

  @override
  List<InputField> fields(DateTime today) => _fields;

  @override
  CalculationReport calculate(FormValues values, DateTime today) {
    final start = values.number('start');
    final end = values.number('end');
    final months = termMonths(values);
    final rate = const ReturnRates().cagr(
      start: start,
      end: end,
      months: months,
    );
    return CalculationReport(
      headline: Figure('Growth a year (CAGR)', IndianFormat.percentOf(rate)),
      comment: end >= start
          ? 'The steady yearly rate that turns the first value into the '
                'second.'
          : 'It lost value, so the yearly rate is negative.',
      figures: [
        Figure('Start', IndianFormat.rupees(start)),
        Figure('End', IndianFormat.rupees(end)),
        Figure(
          end >= start ? 'Gain' : 'Loss',
          IndianFormat.rupees((end - start).abs()),
        ),
        Figure(
          'Total change',
          IndianFormat.percent(divide((end - start) * hundred, start)),
        ),
        Figure('Time', IndianFormat.duration(months)),
      ],
      notes: const [
        'CAGR looks only at the first and last values. If you added or took '
            'out money in between, use XIRR.',
        'Past growth doesn’t tell you what comes next.',
      ],
    );
  }
}

class XirrForm implements CalculatorForm {
  const XirrForm();

  @override
  List<InputField> fields(DateTime today) => [
    InputField.cashFlows(
      'flows',
      'Money in and out',
      CashFlowText.write([
        CashFlow(DateTime(today.year - 2, today.month), dec('-50000')),
        CashFlow(DateTime(today.year - 1, today.month), dec('-50000')),
        CashFlow(DateTime(today.year, today.month), dec('120000')),
      ]),
    ),
  ];

  @override
  CalculationReport calculate(FormValues values, DateTime today) {
    final flows = CashFlowText.read(values.choice('flows'));
    final rate = const ReturnRates().xirr(flows);
    final paidIn = flows
        .where((flow) => flow.amount < zero)
        .fold(zero, (sum, flow) => sum - flow.amount);
    final received = flows
        .where((flow) => flow.amount > zero)
        .fold(zero, (sum, flow) => sum + flow.amount);
    final sorted = [...flows]..sort((a, b) => a.date.compareTo(b.date));
    return CalculationReport(
      headline: Figure('Return a year (XIRR)', IndianFormat.percentOf(rate)),
      comment:
          'Counts how long each amount was invested, unlike a simple '
          'percentage.',
      figures: [
        Figure('Invested', IndianFormat.rupees(paidIn)),
        Figure('Received', IndianFormat.rupees(received)),
        Figure(
          received >= paidIn ? 'Gain' : 'Loss',
          IndianFormat.rupees((received - paidIn).abs()),
          isTotal: true,
        ),
      ],
      tables: [
        ReportTable(
          title: 'Dates and amounts',
          columns: const ['Date', 'Invested', 'Received'],
          rows: [
            for (final flow in sorted)
              ReportRow([
                IndianFormat.date(flow.date),
                flow.amount < zero ? IndianFormat.rupees(-flow.amount) : '',
                flow.amount > zero ? IndianFormat.rupees(flow.amount) : '',
              ]),
          ],
        ),
      ],
      notes: const [
        'Add today’s value as an amount received if you still hold the '
            'investment.',
        'A year is 365 days, as in spreadsheet XIRR.',
        'For less than a year, the yearly rate can look very large.',
      ],
    );
  }
}
