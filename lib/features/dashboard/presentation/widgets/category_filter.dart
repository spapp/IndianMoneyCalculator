import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../calculators/domain/entities/calculator.dart';

class CategoryFilter extends StatelessWidget {
  const CategoryFilter({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final CalculatorCategory? selected;
  final ValueChanged<CalculatorCategory?> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      children: [
        for (final category in [null, ...CalculatorCategory.values])
          ChoiceChip(
            label: Text(category?.label ?? 'All'),
            labelStyle: TextStyle(
              color: category == selected ? colors.onPrimary : colors.onSurface,
              fontWeight: FontWeight.w500,
            ),
            selected: category == selected,
            onSelected: (_) => onSelected(category),
          ),
      ],
    );
  }
}
