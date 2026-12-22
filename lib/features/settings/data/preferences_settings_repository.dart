import 'package:shared_preferences/shared_preferences.dart';

import '../domain/entities/theme_preference.dart';
import '../domain/repositories/settings_repository.dart';

class PreferencesSettingsRepository implements SettingsRepository {
  const PreferencesSettingsRepository(this._preferences);

  static const themeKey = 'theme';

  final SharedPreferences _preferences;

  @override
  ThemePreference loadTheme() =>
      ThemePreference.values.asNameMap()[_preferences.getString(themeKey)] ??
      ThemePreference.system;

  @override
  Future<void> saveTheme(ThemePreference preference) =>
      _preferences.setString(themeKey, preference.name);
}
