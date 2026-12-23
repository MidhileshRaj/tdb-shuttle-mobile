import 'package:tbd_shuttle_mobile/features/settings/data/shared_prefs_settings_store.dart';
import 'package:tbd_shuttle_mobile/features/settings/domain/entities/app_info.dart';
import 'package:tbd_shuttle_mobile/features/settings/domain/repositories/settings_ports.dart';
import 'package:tbd_shuttle_mobile/features/settings/domain/usecases/settings_usecases.dart';

/// Composition root of the settings feature.
final class SettingsModule {
  SettingsModule({
    SettingsStore? store,
    AppInfoSource? appInfoSource,
    SystemSettings? systemSettings,
  }) : this._(
         store ?? InMemorySettingsStore(),
         appInfoSource ?? const _UnknownAppInfo(),
         systemSettings ?? const _NoSystemSettings(),
       );

  SettingsModule._(
    SettingsStore store,
    AppInfoSource appInfoSource,
    SystemSettings systemSettings,
  ) : loadTheme = LoadThemePreference(store),
      saveTheme = SaveThemePreference(store),
      loadLanguage = LoadLanguagePreference(store),
      saveLanguage = SaveLanguagePreference(store),
      getAppInfo = GetAppInfo(appInfoSource),
      openSystemSettings = OpenSystemSettings(systemSettings);

  final LoadThemePreference loadTheme;
  final SaveThemePreference saveTheme;
  final LoadLanguagePreference loadLanguage;
  final SaveLanguagePreference saveLanguage;
  final GetAppInfo getAppInfo;
  final OpenSystemSettings openSystemSettings;
}

/// Defaults for tests: no platform behind them.
final class _UnknownAppInfo implements AppInfoSource {
  const _UnknownAppInfo();

  @override
  Future<AppInfo?> load() async => null;
}

final class _NoSystemSettings implements SystemSettings {
  const _NoSystemSettings();

  @override
  Future<bool> openAppSettings() async => false;
}
