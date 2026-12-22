import '../../../calculators/domain/entities/calculator.dart';

class ToggleFavorite {
  const ToggleFavorite();

  List<CalculatorId> call(List<CalculatorId> favorites, CalculatorId id) =>
      favorites.contains(id)
      ? [
          for (final favorite in favorites)
            if (favorite != id) favorite,
        ]
      : [...favorites, id];
}
