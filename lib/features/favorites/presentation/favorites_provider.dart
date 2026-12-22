import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/preferences_provider.dart';
import '../../calculators/domain/entities/calculator.dart';
import '../data/preferences_favorites_repository.dart';
import '../domain/repositories/favorites_repository.dart';
import '../domain/usecases/toggle_favorite.dart';

final favoritesRepositoryProvider = Provider<FavoritesRepository>(
  (ref) => PreferencesFavoritesRepository(ref.watch(preferencesProvider)),
);

final favoritesProvider =
    NotifierProvider<FavoritesNotifier, List<CalculatorId>>(
      FavoritesNotifier.new,
    );

class FavoritesNotifier extends Notifier<List<CalculatorId>> {
  @override
  List<CalculatorId> build() => ref.watch(favoritesRepositoryProvider).load();

  Future<void> toggle(CalculatorId id) {
    state = const ToggleFavorite()(state, id);
    return ref.read(favoritesRepositoryProvider).save(state);
  }
}
