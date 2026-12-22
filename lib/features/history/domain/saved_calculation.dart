import '../../calculators/domain/entities/calculator.dart';

/// One calculation the user can go back to. Only the inputs are kept: opening
/// it works the result out again with the current rules.
class SavedCalculation {
  const SavedCalculation({
    required this.calculator,
    required this.values,
    required this.resultLabel,
    required this.resultValue,
    required this.updatedAt,
    this.id,
    this.name,
  });

  /// Null until it is stored.
  final int? id;
  final CalculatorId calculator;
  final Map<String, String> values;

  /// The result when it was stored, for the list.
  final String resultLabel;
  final String resultValue;
  final DateTime updatedAt;

  /// Set when the user saved it. Unnamed ones are history and expire.
  final String? name;

  bool get isSaved => name != null;

  SavedCalculation copyWith({int? id, String? name}) => SavedCalculation(
    id: id ?? this.id,
    calculator: calculator,
    values: values,
    resultLabel: resultLabel,
    resultValue: resultValue,
    updatedAt: updatedAt,
    name: name ?? this.name,
  );
}

abstract interface class HistoryRepository {
  /// Newest first.
  Future<List<SavedCalculation>> load();

  /// Adds it, or replaces the one with the same id. Returns the id.
  Future<int> put(SavedCalculation calculation);

  Future<void> delete(int id);

  /// Keeps the newest [keep] unnamed ones.
  Future<void> trimHistory({required int keep});
}
