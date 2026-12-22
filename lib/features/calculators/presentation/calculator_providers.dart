import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/bundled_calculator_repository.dart';
import '../domain/entities/calculator.dart';
import '../domain/entities/calculator_form.dart';
import '../domain/repositories/calculator_repository.dart';
import 'calculator_forms.dart';

final calculatorRepositoryProvider = Provider<CalculatorRepository>(
  (ref) => const BundledCalculatorRepository(),
);

final calculatorsProvider = Provider<List<Calculator>>(
  (ref) => ref.watch(calculatorRepositoryProvider).getAll(),
);

/// Null when nothing in the app has this slug.
final calculatorBySlugProvider = Provider.family<Calculator?, String>((
  ref,
  slug,
) {
  for (final calculator in ref.watch(calculatorsProvider)) {
    if (calculator.id.slug == slug) return calculator;
  }
  return null;
});

final calculatorFormsProvider = Provider<Map<CalculatorId, CalculatorForm>>(
  (ref) => allCalculatorForms(),
);
