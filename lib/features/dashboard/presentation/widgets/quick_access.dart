import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../calculators/domain/entities/calculator.dart';
import '../../../calculators/presentation/calculator_style.dart';
import '../dashboard_view_model.dart';

/// Favourites, recent and most used share one space, so the same few
/// calculators aren't repeated in three sections.
class QuickAccess extends StatefulWidget {
  const QuickAccess({required this.lists, super.key});

  final QuickLists lists;

  @override
  State<QuickAccess> createState() => _QuickAccessState();
}

class _QuickAccessState extends State<QuickAccess> {
  /// Opens on favourites if there are any, otherwise on recent.
  late int _tab = widget.lists.favorites.isEmpty ? 1 : 0;

  @override
  Widget build(BuildContext context) {
    final (items, emptyText) = switch (_tab) {
      0 => (widget.lists.favorites, 'Tap a star to keep a calculator here.'),
      1 => (widget.lists.recent, 'Calculators you open will appear here.'),
      _ => (
        widget.lists.mostUsed,
        'Calculators you open often will appear here.',
      ),
    };
    final theme = Theme.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    // Material's fixed tab height clips large text.
    final tabHeight = math.max(
      48.0,
      MediaQuery.textScalerOf(context).scale(18) * 1.5 + AppSpacing.md,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DefaultTabController(
          length: 3,
          initialIndex: _tab,
          child: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            dividerColor: Colors.transparent,
            labelPadding: const EdgeInsets.only(right: AppSpacing.xl),
            indicatorSize: TabBarIndicatorSize.label,
            labelStyle: theme.textTheme.titleMedium,
            unselectedLabelStyle: theme.textTheme.titleMedium,
            onTap: (index) => setState(() => _tab = index),
            tabs: [
              for (final label in const ['Favourites', 'Recent', 'Most used'])
                Tab(height: tabHeight, text: label),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AnimatedSwitcher(
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 200),
          layoutBuilder: (current, previous) => Stack(
            alignment: Alignment.topLeft,
            children: [...previous, ?current],
          ),
          child: items.isEmpty
              ? Padding(
                  key: ValueKey('empty-$_tab'),
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                  child: Text(emptyText, style: theme.textTheme.bodyMedium),
                )
              : Wrap(
                  key: ValueKey('items-$_tab'),
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final calculator in items)
                      _QuickTile(calculator: calculator),
                  ],
                ),
        ),
      ],
    );
  }
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({required this.calculator});

  final Calculator calculator;

  @override
  Widget build(BuildContext context) {
    final colors = calculator.colorsOf(context);
    return FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: colors.paper,
        foregroundColor: colors.ink,
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      ),
      onPressed: () => context.push(AppRoutes.calculator(calculator.id.slug)),
      icon: Icon(calculator.icon, size: 20),
      label: Text(calculator.name),
    );
  }
}
