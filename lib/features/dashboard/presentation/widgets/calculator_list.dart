import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../calculators/domain/entities/calculator.dart';
import '../../../calculators/presentation/calculator_style.dart';
import '../../../favorites/presentation/favorite_button.dart';
import 'calculator_grid.dart';

/// Featured calculators as cards, the rest as compact rows.
class CalculatorList extends StatelessWidget {
  const CalculatorList({required this.calculators, super.key});

  final List<Calculator> calculators;

  static const _twoColumnWidth = 720.0;

  @override
  Widget build(BuildContext context) {
    final featured = calculators.where((c) => c.isFeatured).toList();
    final others = calculators.where((c) => !c.isFeatured).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (featured.isNotEmpty) CalculatorGrid(calculators: featured),
        if (featured.isNotEmpty && others.isNotEmpty)
          const SizedBox(height: AppSpacing.lg),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= _twoColumnWidth ? 2 : 1;
            final width =
                (constraints.maxWidth - AppSpacing.md * (columns - 1)) /
                columns;
            return Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.sm,
              children: [
                for (final calculator in others)
                  SizedBox(
                    width: width,
                    child: CalculatorRow(calculator: calculator),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class CalculatorRow extends StatelessWidget {
  const CalculatorRow({required this.calculator, super.key});

  final Calculator calculator;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = calculator.colorsOf(context);
    return Material(
      color: theme.colorScheme.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(AppSpacing.lg),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.only(
          left: AppSpacing.md,
          right: AppSpacing.xs,
        ),
        leading: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.paper,
            borderRadius: BorderRadius.circular(AppSpacing.md),
          ),
          child: SizedBox.square(
            dimension: 44,
            child: Icon(calculator.icon, color: colors.ink),
          ),
        ),
        title: Text(calculator.name, style: theme.textTheme.titleMedium),
        subtitle: Text(calculator.summary),
        trailing: FavoriteButton(id: calculator.id, name: calculator.name),
        onTap: () => context.push(AppRoutes.calculator(calculator.id.slug)),
      ),
    );
  }
}
