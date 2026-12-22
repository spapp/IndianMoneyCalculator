import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/engraved_pattern.dart';
import '../../domain/entities/calculator.dart';
import '../../domain/entities/report.dart';
import '../calculator_style.dart';

/// The answer, always on screen while the inputs change. Printed like a
/// rupee note in the calculator's own colour.
class ResultBar extends StatelessWidget {
  const ResultBar({required this.calculator, required this.report, super.key});

  final Calculator calculator;

  /// Null while an input needs fixing.
  final CalculationReport? report;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = calculator.colorsOf(context);
    final headline = report?.headline;
    return Semantics(
      liveRegion: true,
      container: true,
      child: ColoredBox(
        color: colors.paper,
        child: CustomPaint(
          painter: EngravedPattern(
            color: colors.ink.withValues(alpha: 0.14),
            petals: calculator.petals,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  headline?.label ?? 'No result yet',
                  style: text.bodyMedium?.copyWith(color: colors.ink),
                ),
                if (headline == null)
                  Text(
                    'Fix the highlighted box',
                    style: text.titleMedium?.copyWith(color: colors.ink),
                  )
                else
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      headline.value,
                      maxLines: 1,
                      style: text.headlineMedium?.copyWith(
                        color: colors.ink,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
