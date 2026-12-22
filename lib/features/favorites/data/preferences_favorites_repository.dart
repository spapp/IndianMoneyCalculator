import 'package:shared_preferences/shared_preferences.dart';

import '../../calculators/domain/entities/calculator.dart';
import '../domain/repositories/favorites_repository.dart';

class PreferencesFavoritesRepository implements FavoritesRepository {
  const PreferencesFavoritesRepository(this._preferences);

  static const key = 'favorites';

  final SharedPreferences _preferences;

  @override
  List<CalculatorId> load() => [
    for (final slug in _preferences.getStringList(key) ?? const <String>[])
      ?CalculatorId.fromSlug(slug),
  ];

  @override
  Future<void> save(List<CalculatorId> favorites) =>
      _preferences.setStringList(key, [for (final id in favorites) id.slug]);
}
