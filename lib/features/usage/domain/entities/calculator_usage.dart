import '../../../calculators/domain/entities/calculator.dart';

/// How often a calculator was opened, and when it was last opened.
class CalculatorUsage {
  const CalculatorUsage({
    required this.id,
    required this.openCount,
    required this.lastOpened,
  });

  final CalculatorId id;
  final int openCount;
  final DateTime lastOpened;
}
