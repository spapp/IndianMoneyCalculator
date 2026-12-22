import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../calculators/domain/entities/calculator.dart';
import '../../calculators/domain/usecases/search_calculators.dart';
import '../../calculators/presentation/calculator_providers.dart';
import '../../favorites/presentation/favorites_provider.dart';
import '../../usage/domain/usecases/rank_usage.dart';
import '../../usage/presentation/usage_provider.dart';

@immutable
class DashboardFilter {
  const DashboardFilter({this.query = '', this.category});

  final String query;

  /// Null means all categories.
  final CalculatorCategory? category;

  bool get isSearching => query.trim().isNotEmpty;
}

final dashboardFilterProvider =
    NotifierProvider<DashboardFilterNotifier, DashboardFilter>(
      DashboardFilterNotifier.new,
    );

class DashboardFilterNotifier extends Notifier<DashboardFilter> {
  @override
  DashboardFilter build() => const DashboardFilter();

  void search(String query) =>
      state = DashboardFilter(query: query, category: state.category);

  void showCategory(CalculatorCategory? category) =>
      state = DashboardFilter(query: state.query, category: category);
}

/// A search looks through everything; the category applies when not searching.
final visibleCalculatorsProvider = Provider<List<Calculator>>((ref) {
  final all = ref.watch(calculatorsProvider);
  final filter = ref.watch(dashboardFilterProvider);
  if (filter.isSearching) {
    return const SearchCalculators()(all, filter.query);
  }
  if (filter.category == null) return all;
  return all.where((c) => c.category == filter.category).toList();
});

@immutable
class QuickLists {
  const QuickLists({
    required this.favorites,
    required this.recent,
    required this.mostUsed,
  });

  final List<Calculator> favorites;
  final List<Calculator> recent;
  final List<Calculator> mostUsed;

  bool get isEmpty => favorites.isEmpty && recent.isEmpty && mostUsed.isEmpty;
}

final quickListsProvider = Provider<QuickLists>((ref) {
  final byId = {for (final c in ref.watch(calculatorsProvider)) c.id: c};
  List<Calculator> resolve(List<CalculatorId> ids) => [
    for (final id in ids) ?byId[id],
  ];

  final usage = ref.watch(usageProvider);
  return QuickLists(
    favorites: resolve(ref.watch(favoritesProvider)),
    recent: resolve(const RankUsage().recent(usage)),
    mostUsed: resolve(const RankUsage().mostUsed(usage)),
  );
});
