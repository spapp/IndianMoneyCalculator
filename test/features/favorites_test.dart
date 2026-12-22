import 'package:flutter_test/flutter_test.dart';
import 'package:indian_money_calculator/features/calculators/domain/entities/calculator.dart';
import 'package:indian_money_calculator/features/favorites/data/preferences_favorites_repository.dart';
import 'package:indian_money_calculator/features/favorites/domain/usecases/toggle_favorite.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('toggle adds to the end, then removes', () {
    const toggle = ToggleFavorite();
    final added = toggle([CalculatorId.gst], CalculatorId.emi);
    expect(added, [CalculatorId.gst, CalculatorId.emi]);
    expect(toggle(added, CalculatorId.gst), [CalculatorId.emi]);
  });

  test('favourites survive a restart; unknown ones are skipped', () async {
    SharedPreferences.setMockInitialValues({
      PreferencesFavoritesRepository.key: ['ppf', 'from-a-newer-version'],
    });
    final repository = PreferencesFavoritesRepository(
      await SharedPreferences.getInstance(),
    );
    expect(repository.load(), [CalculatorId.ppf]);

    await repository.save([CalculatorId.sip, CalculatorId.ppf]);
    expect(repository.load(), [CalculatorId.sip, CalculatorId.ppf]);
  });
}
