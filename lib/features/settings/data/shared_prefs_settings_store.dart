import 'package:shared_preferences/shared_preferences.dart';
import 'package:tbd_shuttle_mobile/features/settings/domain/entities/language_preference.dart';
import 'package:tbd_shuttle_mobile/features/settings/domain/entities/theme_preference.dart';
import 'package:tbd_shuttle_mobile/features/settings/domain/repositories/settings_ports.dart';

final class SharedPrefsSettingsStore implements SettingsStore {
  const SharedPrefsSettingsStore(this._prefs);

  static const String themeKey = 'settings.theme';
  static const String languageKey = 'settings.language';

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

  @override
  Future<LanguagePreference> loadLanguage() async {
    try {
      return LanguagePreference.fromName(_prefs.getString(languageKey));
    } on Object {
      return LanguagePreference.system;
    }
  }

  @override
  Future<void> saveLanguage(LanguagePreference value) async {
    try {
      await _prefs.setString(languageKey, value.name);
    } on Object {
      // Not fatal: the phone's language is used next launch.
    }
  }
}

/// In-memory store for tests and as the default when nothing is persisted.
final class InMemorySettingsStore implements SettingsStore {
  InMemorySettingsStore([
    this.theme = ThemePreference.system,
    this.language = LanguagePreference.system,
  ]);

  ThemePreference theme;
  LanguagePreference language;

  @override
  Future<ThemePreference> loadTheme() async => theme;

  @override
  Future<void> saveTheme(ThemePreference value) async => theme = value;

  @override
  Future<LanguagePreference> loadLanguage() async => language;

  @override
  Future<void> saveLanguage(LanguagePreference value) async => language = value;
}
