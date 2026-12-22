import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/engraved_pattern.dart';
import '../../../calculators/domain/entities/calculator.dart';
import '../../../calculators/presentation/calculator_style.dart';
import '../../../favorites/presentation/favorite_button.dart';

class CalculatorCard extends StatelessWidget {
  const CalculatorCard({required this.calculator, super.key});

  final Calculator calculator;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = calculator.colorsOf(context);
    return Material(
      color: colors.paper,
      borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          InkWell(
            onTap: () => context.push(AppRoutes.calculator(calculator.id.slug)),
            child: CustomPaint(
              painter: EngravedPattern(
                color: colors.ink.withValues(alpha: 0.14),
                petals: calculator.petals,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 156),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Icon(calculator.icon, color: colors.ink, size: 28),
                      const SizedBox(height: AppSpacing.xl),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            calculator.name,
                            style: text.titleLarge?.copyWith(color: colors.ink),
                          ),
                          Text(
                            calculator.summary,
                            style: text.bodyMedium?.copyWith(color: colors.ink),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: AppSpacing.xs,
            right: AppSpacing.xs,
            child: FavoriteButton(
              id: calculator.id,
              name: calculator.name,
              color: colors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
