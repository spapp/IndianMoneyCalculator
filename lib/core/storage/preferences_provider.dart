import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Opened once in `main` and supplied there, so every repository can read
/// saved values without waiting.
final preferencesProvider = Provider<SharedPreferences>(
  (ref) => throw StateError('preferencesProvider must be overridden in main'),
);
