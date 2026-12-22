import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/preferences_provider.dart';
import '../data/preferences_settings_repository.dart';
import '../domain/entities/theme_preference.dart';
import '../domain/repositories/settings_repository.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => PreferencesSettingsRepository(ref.watch(preferencesProvider)),
);

final themePreferenceProvider =
    NotifierProvider<ThemePreferenceNotifier, ThemePreference>(
      ThemePreferenceNotifier.new,
    );

class ThemePreferenceNotifier extends Notifier<ThemePreference> {
  @override
  ThemePreference build() => ref.watch(settingsRepositoryProvider).loadTheme();

  Future<void> select(ThemePreference preference) {
    state = preference;
    return ref.read(settingsRepositoryProvider).saveTheme(preference);
  }
}

extension ThemePreferenceUi on ThemePreference {
  ThemeMode get themeMode => switch (this) {
    ThemePreference.system => ThemeMode.system,
    ThemePreference.light => ThemeMode.light,
    ThemePreference.dark => ThemeMode.dark,
  };

  String get label => switch (this) {
    ThemePreference.system => 'Same as phone',
    ThemePreference.light => 'Light',
    ThemePreference.dark => 'Dark',
  };
}
