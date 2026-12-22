import '../../../calculators/domain/entities/calculator.dart';
import '../entities/calculator_usage.dart';

class RecordOpen {
  const RecordOpen();

  List<CalculatorUsage> call(
    List<CalculatorUsage> usage,
    CalculatorId id,
    DateTime now,
  ) {
    var count = 1;
    final others = <CalculatorUsage>[];
    for (final entry in usage) {
      if (entry.id == id) {
        count += entry.openCount;
      } else {
        others.add(entry);
      }
    }
    return [
      ...others,
      CalculatorUsage(id: id, openCount: count, lastOpened: now),
    ];
  }
}
