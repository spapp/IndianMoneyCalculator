import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/calculator.dart';
import '../../domain/entities/report.dart';
import '../../domain/usecases/write_summary.dart';
import '../calculator_style.dart';
import 'growth_chart_view.dart';
import 'report_table_view.dart';
import 'split_chart_view.dart';

/// Everything about a result below its headline.
class ResultDetails extends StatelessWidget {
  const ResultDetails({
    required this.calculator,
    required this.report,
    required this.actions,
    super.key,
  });

  final Calculator calculator;
  final CalculationReport report;
  final Widget actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = calculator.colorsOf(context);
    final grey = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    const gap = SizedBox(height: AppSpacing.xl);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (report.comment case final comment?) ...[
          Text(comment, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.md),
        ],
        for (final figure in report.figures) _FigureRow(figure),
        if (report.chart case final chart?) ...[
          gap,
          switch (chart) {
            SplitChart() => SplitChartView(chart: chart, colors: colors),
            GrowthChart() => GrowthChartView(chart: chart, colors: colors),
          },
        ],
        gap,
        for (final (index, table) in report.tables.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: ReportTableView(
              key: ValueKey('table-$index-${table.title}'),
              table: table,
            ),
          ),
        if (report.tables.isNotEmpty) const SizedBox(height: AppSpacing.md),
        actions,
        gap,
        _heading(theme, 'What this assumes'),
        for (final note in report.notes)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Text(note, style: grey),
          ),
        if (report.rules case final rules?) ...[
          const SizedBox(height: AppSpacing.lg),
          _heading(theme, 'Rules used'),
          if (rules.warning case final warning?)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 20,
                    color: theme.colorScheme.error,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(warning, style: theme.textTheme.bodyMedium),
                  ),
                ],
              ),
            ),
          Text(rules.period, style: grey),
          const SizedBox(height: AppSpacing.xs),
          Text('${rules.source}. Checked ${rules.checked}.', style: grey),
        ],
        const SizedBox(height: AppSpacing.lg),
        Text(WriteSummary.disclaimer, style: grey),
      ],
    );
  }

  static Widget _heading(ThemeData theme, String text) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: Semantics(
      header: true,
      child: Text(text, style: theme.textTheme.titleMedium),
    ),
  );
}

class _FigureRow extends StatelessWidget {
  const _FigureRow(this.figure);

  final Figure figure;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MergeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: theme.colorScheme.outlineVariant),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  figure.label,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  figure.value,
                  textAlign: TextAlign.end,
                  style:
                      (figure.isTotal
                              ? theme.textTheme.titleLarge
                              : theme.textTheme.titleMedium)
                          ?.copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
