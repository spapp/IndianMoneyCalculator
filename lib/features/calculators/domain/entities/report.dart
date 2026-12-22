/// A finished calculation, ready to show, share, print or save. Values are
/// already formatted, so every place shows the same figures.
class CalculationReport {
  const CalculationReport({
    required this.headline,
    required this.figures,
    required this.notes,
    this.comment,
    this.chart,
    this.tables = const [],
    this.rules,
  });

  final Figure headline;

  /// One plain sentence about the result.
  final String? comment;
  final List<Figure> figures;
  final ChartData? chart;
  final List<ReportTable> tables;

  /// What the calculation assumes.
  final List<String> notes;
  final RulesStamp? rules;
}

class Figure {
  const Figure(this.label, this.value, {this.isTotal = false});

  final String label;
  final String value;
  final bool isTotal;
}

/// Which dated rules a result used.
class RulesStamp {
  const RulesStamp({
    required this.period,
    required this.source,
    required this.checked,
    this.warning,
  });

  final String period;
  final String source;
  final String checked;

  /// Set when newer rules may exist.
  final String? warning;
}

sealed class ChartData {
  const ChartData();
}

/// Parts of a whole.
class SplitChart extends ChartData {
  const SplitChart(this.parts);

  final List<ChartPart> parts;
}

class ChartPart {
  const ChartPart(this.label, this.amount, this.text);

  final String label;
  final double amount;
  final String text;
}

/// What was put in and what it became, over time.
class GrowthChart extends ChartData {
  const GrowthChart({
    required this.baseLabel,
    required this.valueLabel,
    required this.points,
  });

  final String baseLabel;
  final String valueLabel;
  final List<ChartPoint> points;
}

class ChartPoint {
  const ChartPoint(this.years, this.base, this.value);

  final double years;
  final double base;
  final double value;
}

class ReportTable {
  const ReportTable({
    required this.title,
    required this.columns,
    required this.rows,
  });

  final String title;
  final List<String> columns;
  final List<ReportRow> rows;
}

class ReportRow {
  const ReportRow(this.cells, {this.details = const []});

  final List<String> cells;

  /// Smaller rows shown when this one is opened.
  final List<List<String>> details;
}
