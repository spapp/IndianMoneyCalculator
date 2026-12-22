import 'package:decimal/decimal.dart';

import '../../../core/format/indian_format.dart';
import '../../../core/money/interest.dart';
import '../domain/entities/input_field.dart';
import '../domain/entities/report.dart';

/// Pieces shared by several calculators' forms.

const assumedReturnNote =
    'The return is your assumption, not a promise. Real returns go up and '
    'down and can be negative.';

/// "Years" and "extra months", asked side by side.
List<InputField> termFields({
  required String years,
  String months = '0',
  int maxYears = 40,
  int? sliderMax,
}) => [
  InputField.whole(
    'years',
    'Years',
    years,
    min: '0',
    max: '$maxYears',
    optional: true,
    slider: SliderRange(0, (sliderMax ?? maxYears).toDouble(), 1),
  ),
  InputField.whole(
    'months',
    'Extra months',
    months,
    min: '0',
    max: '11',
    optional: true,
  ),
];

int termMonths(FormValues values) =>
    values.whole('years') * 12 + values.whole('months');

InputField yearsField(String initial, {int max = 50, int sliderMax = 40}) =>
    InputField.whole(
      'years',
      'Years',
      initial,
      min: '1',
      max: '$max',
      slider: SliderRange(1, sliderMax.toDouble(), 1),
    );

ChartPart rupeePart(String label, Decimal amount) =>
    ChartPart(label, amount.toDouble(), IndianFormat.rupees(amount));

GrowthChart growthChart(
  List<GrowthPoint> points, {
  String base = 'You put in',
  String value = 'Value',
  bool isOneTime = false,
}) => GrowthChart(
  baseLabel: base,
  valueLabel: value,
  points: [
    // A single deposit is there from the start; regular ones begin at nothing.
    if (isOneTime)
      ChartPoint(
        0,
        points.first.invested.toDouble(),
        points.first.invested.toDouble(),
      )
    else
      const ChartPoint(0, 0, 0),
    for (final point in points)
      ChartPoint(
        point.months / 12,
        point.invested.toDouble(),
        point.value.toDouble(),
      ),
  ],
);

ReportTable growthTable(
  List<GrowthPoint> points, {
  String base = 'Put in',
  String value = 'Value',
}) => ReportTable(
  title: 'Year by year',
  columns: ['After', base, value],
  rows: [
    for (final point in points)
      ReportRow([
        IndianFormat.duration(point.months),
        IndianFormat.rupees(point.invested),
        IndianFormat.rupees(point.value),
      ]),
  ],
);
