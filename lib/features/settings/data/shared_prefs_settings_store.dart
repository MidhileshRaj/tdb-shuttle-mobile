import 'package:shared_preferences/shared_preferences.dart';
import 'package:tbd_shuttle_mobile/features/settings/domain/entities/theme_preference.dart';
import 'package:tbd_shuttle_mobile/features/settings/domain/repositories/settings_ports.dart';

final class SharedPrefsSettingsStore implements SettingsStore {
  const SharedPrefsSettingsStore(this._prefs);

  static const String themeKey = 'settings.theme';

  final SharedPreferences _prefs;

  @override
  Future<ThemePreference> loadTheme() async {
    try {
      return ThemePreference.fromName(_prefs.getString(themeKey));
    } on Object {
      return ThemePreference.system;
    }
  }

  @override
  Future<void> saveTheme(ThemePreference value) async {
    try {
      await _prefs.setString(themeKey, value.name);
    } on Object {
      // Not fatal: the default theme returns next launch.
    }
  }
}

/// In-memory store for tests and as the default when nothing is persisted.
final class InMemorySettingsStore implements SettingsStore {
  InMemorySettingsStore([this.theme = ThemePreference.system]);

  ThemePreference theme;

  @override
  Future<ThemePreference> loadTheme() async => theme;

  @override
  Future<void> saveTheme(ThemePreference value) async => theme = value;
}
