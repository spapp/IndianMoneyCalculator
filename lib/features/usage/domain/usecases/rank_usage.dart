import '../../../calculators/domain/entities/calculator.dart';
import '../entities/calculator_usage.dart';

/// Turns the usage log into the dashboard's Recent and Most used lists.
class RankUsage {
  const RankUsage();

  static const limit = 4;

  /// One visit is not a habit, so Most used starts at two.
  static const minimumOpens = 2;

  List<CalculatorId> recent(List<CalculatorUsage> usage) =>
      _top([...usage]..sort(_newestFirst));

  List<CalculatorId> mostUsed(List<CalculatorUsage> usage) => _top(
    usage.where((entry) => entry.openCount >= minimumOpens).toList()
      ..sort((a, b) {
        final byCount = b.openCount.compareTo(a.openCount);
        return byCount != 0 ? byCount : _newestFirst(a, b);
      }),
  );

  static int _newestFirst(CalculatorUsage a, CalculatorUsage b) =>
      b.lastOpened.compareTo(a.lastOpened);

  static List<CalculatorId> _top(List<CalculatorUsage> sorted) => [
    for (final entry in sorted.take(limit)) entry.id,
  ];
}
