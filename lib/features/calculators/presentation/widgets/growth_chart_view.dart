import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../core/format/indian_format.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/note_colors.dart';
import '../../domain/entities/report.dart';

/// What went in (dashed) and what it became (solid), year by year.
class GrowthChartView extends StatelessWidget {
  const GrowthChartView({required this.chart, required this.colors, super.key});

  final GrowthChart chart;
  final NotePair colors;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final grey = theme.colorScheme.onSurfaceVariant;
    final last = chart.points.last;
    final small = theme.textTheme.bodySmall?.copyWith(color: grey);
    final textScale = MediaQuery.textScalerOf(context).scale(12) / 12;
    final leftWidth = 72 * textScale;
    final highest = chart.points.fold(
      1.0,
      (top, point) => math.max(top, math.max(point.base, point.value)),
    );

    LineChartBarData line(
      double Function(ChartPoint point) pick, {
      required bool isMain,
    }) => LineChartBarData(
      spots: [
        for (final point in chart.points) FlSpot(point.years, pick(point)),
      ],
      color: isMain ? colors.ink : grey,
      barWidth: isMain ? 3 : 2,
      dashArray: isMain ? null : const [6, 5],
      isStrokeCapRound: true,
      dotData: FlDotData(show: chart.points.length == 1),
      belowBarData: BarAreaData(
        show: isMain,
        color: colors.paper.withValues(alpha: 0.6),
      ),
    );

    return Semantics(
      label:
          'Chart. After ${IndianFormat.duration((last.years * 12).round())}, '
          '${chart.baseLabel} ${IndianFormat.shortRupees(last.base)}, '
          '${chart.valueLabel} ${IndianFormat.shortRupees(last.value)}.',
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: AppSpacing.lg,
              children: [
                _Key(color: colors.ink, label: chart.valueLabel, dashed: false),
                _Key(color: grey, label: chart.baseLabel, dashed: true),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              height: 200 * textScale.clamp(1.0, 1.4),
              child: LayoutBuilder(
                builder: (context, constraints) => LineChart(
                  LineChartData(
                    minX: 0,
                    minY: 0,
                    maxY: highest * 1.08,
                    gridData: FlGridData(
                      drawVerticalLine: false,
                      horizontalInterval: highest / 3,
                      getDrawingHorizontalLine: (_) => FlLine(
                        color: theme.colorScheme.outlineVariant,
                        strokeWidth: 1,
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(),
                      rightTitles: const AxisTitles(),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: leftWidth,
                          interval: highest / 3,
                          maxIncluded: false,
                          getTitlesWidget: (value, meta) => SideTitleWidget(
                            meta: meta,
                            child: Text(_axis(value), style: small),
                          ),
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 24 * textScale,
                          interval: _yearStep(
                            last.years,
                            (constraints.maxWidth - leftWidth) /
                                (52 * textScale),
                          ),
                          maxIncluded: false,
                          getTitlesWidget: (value, meta) => SideTitleWidget(
                            meta: meta,
                            child: Text(
                              value == 0 ? 'Start' : 'Yr ${value.round()}',
                              style: small,
                            ),
                          ),
                        ),
                      ),
                    ),
                    lineTouchData: LineTouchData(
                      touchTooltipData: LineTouchTooltipData(
                        fitInsideHorizontally: true,
                        fitInsideVertically: true,
                        getTooltipColor: (_) =>
                            theme.colorScheme.inverseSurface,
                        getTooltipItems: (spots) => [
                          for (final spot in spots)
                            LineTooltipItem(
                              IndianFormat.shortRupees(spot.y),
                              TextStyle(
                                color: theme.colorScheme.onInverseSurface,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                        ],
                      ),
                    ),
                    lineBarsData: [
                      line((point) => point.value, isMain: true),
                      line((point) => point.base, isMain: false),
                    ],
                  ),
                  duration: Duration.zero,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _axis(double value) {
    if (value >= 1e7) return '₹${_short(value / 1e7)} cr';
    if (value >= 1e5) return '₹${_short(value / 1e5)} L';
    if (value >= 1e3) return '₹${_short(value / 1e3)} k';
    return '₹${value.round()}';
  }

  static String _short(double value) =>
      value >= 100 ? value.toStringAsFixed(0) : value.toStringAsFixed(1);

  /// Years between labels, so that no more than [room] of them are drawn.
  static double _yearStep(double years, double room) =>
      math.max(1, years / room.clamp(1, 6)).ceilToDouble();
}

class _Key extends StatelessWidget {
  const _Key({required this.color, required this.label, required this.dashed});

  final Color color;
  final String label;
  final bool dashed;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 0; i < (dashed ? 2 : 1); i++)
        Container(
          width: dashed ? 8 : 20,
          height: 3,
          margin: const EdgeInsets.only(right: 3),
          color: color,
        ),
      const SizedBox(width: AppSpacing.xs),
      Flexible(
        child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
      ),
    ],
  );
}
