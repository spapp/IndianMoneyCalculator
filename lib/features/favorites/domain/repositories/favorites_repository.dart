import '../../../calculators/domain/entities/calculator.dart';

abstract interface class FavoritesRepository {
  /// In the order they were added.
  List<CalculatorId> load();

  Future<void> save(List<CalculatorId> favorites);
}
