import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/note_colors.dart';
import '../../domain/entities/report.dart';

/// Parts of a whole as a ring, with every value written beside its colour.
class SplitChartView extends StatelessWidget {
  const SplitChartView({required this.chart, required this.colors, super.key});

  final SplitChart chart;
  final NotePair colors;

  @override
  Widget build(BuildContext context) {
    final total = chart.parts.fold(0.0, (sum, part) => sum + part.amount);
    if (total <= 0) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final shades = [
      colors.ink,
      Color.lerp(colors.ink, colors.paper, 0.58)!,
      theme.colorScheme.outline,
    ];
    String share(ChartPart part) =>
        '${(part.amount / total * 100).toStringAsFixed(1)}%';

    return Wrap(
      spacing: AppSpacing.xl,
      runSpacing: AppSpacing.lg,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ExcludeSemantics(
          child: SizedBox.square(
            dimension: 132,
            child: PieChart(
              PieChartData(
                startDegreeOffset: -90,
                sectionsSpace: 3,
                centerSpaceRadius: 40,
                pieTouchData: PieTouchData(enabled: false),
                sections: [
                  for (final (index, part) in chart.parts.indexed)
                    PieChartSectionData(
                      value: part.amount,
                      color: shades[index % shades.length],
                      radius: 24,
                      showTitle: false,
                    ),
                ],
              ),
              duration: Duration.zero,
            ),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (index, part) in chart.parts.indexed)
              MergeSemantics(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.xs),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: shades[index % shades.length],
                            borderRadius: BorderRadius.circular(3),
                          ),
                          child: const SizedBox.square(dimension: 12),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Flexible(
                        child: Text.rich(
                          TextSpan(
                            text: '${part.label}, ${share(part)}\n',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            children: [
                              TextSpan(
                                text: part.text,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
