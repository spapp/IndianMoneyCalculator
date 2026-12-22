import '../entities/calculator.dart';

abstract interface class CalculatorRepository {
  /// Every calculator, in dashboard order.
  List<Calculator> getAll();
}
