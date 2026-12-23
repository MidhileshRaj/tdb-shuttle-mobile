import 'package:tbd_shuttle_mobile/features/settings/domain/entities/app_info.dart';
import 'package:tbd_shuttle_mobile/features/settings/domain/entities/language_preference.dart';
import 'package:tbd_shuttle_mobile/features/settings/domain/entities/theme_preference.dart';

/// On-device storage of app preferences. Implementations never throw:
/// losing a preference only means its default comes back.
abstract interface class SettingsStore {
  Future<ThemePreference> loadTheme();

  Future<void> saveTheme(ThemePreference value);

  Future<LanguagePreference> loadLanguage();

  Future<void> saveLanguage(LanguagePreference value);
}

/// Version information of the installed app.
abstract interface class AppInfoSource {
  /// Null when the platform can't tell.
  Future<AppInfo?> load();
}

/// The phone's own settings page for this app, where the pilgrim can review
/// or change what the app may access.
abstract interface class SystemSettings {
  /// False when the page could not be opened (e.g. unsupported platform).
  Future<bool> openAppSettings();
}
