import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../calculators/domain/entities/calculator.dart';
import 'calculator_card.dart';

/// Rows of equal-height cards. A fixed-ratio grid would clip large text.
class CalculatorGrid extends StatelessWidget {
  const CalculatorGrid({required this.calculators, super.key});

  final List<Calculator> calculators;

  static const _minimumCardWidth = 150.0;
  static const _maximumColumns = 3;

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = _minimumCardWidth * textScale.clamp(1.0, 2.0);
        final columns =
            ((constraints.maxWidth + AppSpacing.md) /
                    (cardWidth + AppSpacing.md))
                .floor()
                .clamp(1, _maximumColumns);
        return Column(
          children: [
            for (var start = 0; start < calculators.length; start += columns)
              Padding(
                padding: EdgeInsets.only(top: start == 0 ? 0 : AppSpacing.md),
                child: _row(start, columns),
              ),
          ],
        );
      },
    );
  }

  Widget _row(int start, int columns) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var column = 0; column < columns; column++) ...[
          if (column > 0) const SizedBox(width: AppSpacing.md),
          Expanded(
            child: start + column < calculators.length
                ? CalculatorCard(calculator: calculators[start + column])
                : const SizedBox.shrink(),
          ),
        ],
      ],
    ),
  );
}
