import 'package:decimal/decimal.dart';

import 'return_rates.dart';

/// Keeps a list of cash flows as one line of text, so it is saved like any
/// other input: "2025-01-15:-50000;2026-01-15:60000".
abstract final class CashFlowText {
  static String write(List<CashFlow> flows) =>
      flows.map((flow) => '${_day(flow.date)}:${flow.amount}').join(';');

  /// Skips anything damaged.
  static List<CashFlow> read(String text) => [
    for (final part in text.split(';')) ?_readOne(part.split(':')),
  ];

  static CashFlow? _readOne(List<String> parts) {
    if (parts.length != 2) return null;
    final date = DateTime.tryParse(parts[0]);
    final amount = Decimal.tryParse(parts[1]);
    if (date == null || amount == null) return null;
    return CashFlow(date, amount);
  }

  static String _day(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}
