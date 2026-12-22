import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../calculators/domain/entities/calculator.dart';
import '../domain/entities/calculator_usage.dart';
import '../domain/repositories/usage_repository.dart';

/// Stored as `{"emi": {"count": 3, "last": <ms since epoch>}}`.
class PreferencesUsageRepository implements UsageRepository {
  const PreferencesUsageRepository(this._preferences);

  static const key = 'usage';

  final SharedPreferences _preferences;

  /// Unreadable entries are dropped: losing a shortcut is better than an app
  /// that won't open.
  @override
  List<CalculatorUsage> load() {
    final Object? json;
    try {
      json = jsonDecode(_preferences.getString(key) ?? '{}');
    } on FormatException {
      return const [];
    }
    if (json is! Map<String, Object?>) return const [];
    return [
      for (final MapEntry(key: slug, :value) in json.entries)
        ?_decode(slug, value),
    ];
  }

  static CalculatorUsage? _decode(String slug, Object? value) {
    final id = CalculatorId.fromSlug(slug);
    if (id == null) return null;
    return switch (value) {
      {'count': final int count, 'last': final int last} when count > 0 =>
        CalculatorUsage(
          id: id,
          openCount: count,
          lastOpened: DateTime.fromMillisecondsSinceEpoch(last),
        ),
      _ => null,
    };
  }

  @override
  Future<void> save(List<CalculatorUsage> usage) => _preferences.setString(
    key,
    jsonEncode({
      for (final entry in usage)
        entry.id.slug: {
          'count': entry.openCount,
          'last': entry.lastOpened.millisecondsSinceEpoch,
        },
    }),
  );

  @override
  Future<void> clear() => _preferences.remove(key);
}
