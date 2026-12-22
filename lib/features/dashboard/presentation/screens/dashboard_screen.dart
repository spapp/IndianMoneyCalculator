import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/content_width.dart';
import '../../../ads/presentation/ad_slot.dart';
import '../dashboard_view_model.dart';
import '../widgets/calculator_list.dart';
import '../widgets/category_filter.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/dashboard_search_field.dart';
import '../widgets/no_matches.dart';
import '../widgets/quick_access.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _search.clear();
    ref.read(dashboardFilterProvider.notifier).search('');
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(dashboardFilterProvider);
    final calculators = ref.watch(visibleCalculatorsProvider);
    final quickLists = ref.watch(quickListsProvider);
    const gap = SizedBox(height: AppSpacing.xl);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ContentWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const DashboardHeader(),
                const SizedBox(height: AppSpacing.lg),
                DashboardSearchField(
                  controller: _search,
                  onChanged: ref.read(dashboardFilterProvider.notifier).search,
                  onClear: _clearSearch,
                ),
                gap,
                if (filter.isSearching && calculators.isEmpty)
                  NoMatches(query: filter.query.trim(), onClear: _clearSearch)
                else ...[
                  if (!filter.isSearching) ...[
                    if (!quickLists.isEmpty) ...[
                      QuickAccess(lists: quickLists),
                      gap,
                    ],
                    CategoryFilter(
                      selected: filter.category,
                      onSelected: ref
                          .read(dashboardFilterProvider.notifier)
                          .showCategory,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                  CalculatorList(calculators: calculators),
                ],
                const AdSlot(AdKind.banner),
                gap,
                Text(
                  'Works offline. What you enter stays on this phone.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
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
