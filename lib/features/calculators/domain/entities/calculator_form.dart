import 'input_field.dart';
import 'report.dart';

/// Joins a calculator's inputs to its engine. Knows nothing about widgets.
abstract interface class CalculatorForm {
  /// [today] picks defaults such as the current tax year.
  List<InputField> fields(DateTime today);

  /// Throws InvalidInput when the values can't be used.
  CalculationReport calculate(FormValues values, DateTime today);
}
