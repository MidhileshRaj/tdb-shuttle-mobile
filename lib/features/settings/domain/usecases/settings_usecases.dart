import 'package:tbd_shuttle_mobile/features/settings/domain/entities/app_info.dart';
import 'package:tbd_shuttle_mobile/features/settings/domain/entities/language_preference.dart';
import 'package:tbd_shuttle_mobile/features/settings/domain/entities/theme_preference.dart';
import 'package:tbd_shuttle_mobile/features/settings/domain/repositories/settings_ports.dart';

final class LoadThemePreference {
  const LoadThemePreference(this._store);

  final SettingsStore _store;

  Future<ThemePreference> call() => _store.loadTheme();
}

final class SaveThemePreference {
  const SaveThemePreference(this._store);

  final SettingsStore _store;

  Future<void> call(ThemePreference value) => _store.saveTheme(value);
}

final class LoadLanguagePreference {
  const LoadLanguagePreference(this._store);

  final SettingsStore _store;

  Future<LanguagePreference> call() => _store.loadLanguage();
}

final class SaveLanguagePreference {
  const SaveLanguagePreference(this._store);

  final SettingsStore _store;

  Future<void> call(LanguagePreference value) => _store.saveLanguage(value);
}

final class GetAppInfo {
  const GetAppInfo(this._source);

  final AppInfoSource _source;

  Future<AppInfo?> call() async {
    try {
      return await _source.load();
    } on Object {
      return null;
    }
  }
}

final class OpenSystemSettings {
  const OpenSystemSettings(this._settings);

  final SystemSettings _settings;

  Future<bool> call() async {
    try {
      return await _settings.openAppSettings();
    } on Object {
      return false;
    }
  }
}
