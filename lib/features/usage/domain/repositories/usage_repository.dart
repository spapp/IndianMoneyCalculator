import '../entities/calculator_usage.dart';

abstract interface class UsageRepository {
  List<CalculatorUsage> load();

  Future<void> save(List<CalculatorUsage> usage);

  Future<void> clear();
}
