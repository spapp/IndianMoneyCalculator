import '../entities/calculator.dart';

/// Finds calculators where every typed word starts a word in the name,
/// category, summary or keywords. Name matches come first.
class SearchCalculators {
  const SearchCalculators();

  List<Calculator> call(List<Calculator> calculators, String query) {
    final terms = _words(query);
    if (terms.isEmpty) return calculators;

    final inName = <Calculator>[];
    final elsewhere = <Calculator>[];
    for (final calculator in calculators) {
      final name = _words(calculator.name);
      final everything = [
        ...name,
        ..._words(calculator.category.label),
        ..._words(calculator.summary),
        for (final keyword in calculator.keywords) ..._words(keyword),
      ];
      if (_matches(terms, name)) {
        inName.add(calculator);
      } else if (_matches(terms, everything)) {
        elsewhere.add(calculator);
      }
    }
    return [...inName, ...elsewhere];
  }

  static bool _matches(List<String> terms, List<String> words) =>
      terms.every((term) => words.any((word) => word.startsWith(term)));

  static List<String> _words(String text) => text
      .toLowerCase()
      .split(RegExp(r'[^\p{L}\p{M}\p{N}]+', unicode: true))
      .where((word) => word.isNotEmpty)
      .toList();
}
