import '../entities/theme_preference.dart';

abstract interface class SettingsRepository {
  ThemePreference loadTheme();

  Future<void> saveTheme(ThemePreference preference);
}
