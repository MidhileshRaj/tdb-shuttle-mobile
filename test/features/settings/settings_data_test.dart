import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tbd_shuttle_mobile/app/platform/method_channel_system_settings.dart';
import 'package:tbd_shuttle_mobile/features/settings/data/shared_prefs_settings_store.dart';
import 'package:tbd_shuttle_mobile/features/settings/domain/entities/app_info.dart';
import 'package:tbd_shuttle_mobile/features/settings/domain/entities/language_preference.dart';
import 'package:tbd_shuttle_mobile/features/settings/domain/entities/theme_preference.dart';
import 'package:tbd_shuttle_mobile/features/settings/domain/repositories/settings_ports.dart';
import 'package:tbd_shuttle_mobile/features/settings/domain/usecases/settings_usecases.dart';

class _BrokenSource implements AppInfoSource, SystemSettings {
  @override
  Future<AppInfo?> load() => Future.error(StateError('no platform'));

  @override
  Future<bool> openAppSettings() => Future.error(StateError('no platform'));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('theme preference', () {
    test('unknown or missing names fall back to the system theme', () {
      expect(ThemePreference.fromName(null), ThemePreference.system);
      expect(ThemePreference.fromName('neon'), ThemePreference.system);
      expect(ThemePreference.fromName('dark'), ThemePreference.dark);
    });

    test('is saved and read back after a restart', () async {
      SharedPreferences.setMockInitialValues({});
      final store = SharedPrefsSettingsStore(
        await SharedPreferences.getInstance(),
      );
      expect(await store.loadTheme(), ThemePreference.system);

      await store.saveTheme(ThemePreference.dark);
      final again = SharedPrefsSettingsStore(
        await SharedPreferences.getInstance(),
      );
      expect(await again.loadTheme(), ThemePreference.dark);
    });
  });

  group('language preference', () {
    test('unknown or missing names follow the phone', () {
      expect(LanguagePreference.fromName(null), LanguagePreference.system);
      expect(LanguagePreference.fromName('tamil'), LanguagePreference.system);
      expect(
        LanguagePreference.fromName('malayalam'),
        LanguagePreference.malayalam,
      );
      expect(LanguagePreference.malayalam.languageCode, 'ml');
      expect(LanguagePreference.system.languageCode, isNull);
    });

    test('is saved and read back after a restart', () async {
      SharedPreferences.setMockInitialValues({});
      final store = SharedPrefsSettingsStore(
        await SharedPreferences.getInstance(),
      );
      expect(await store.loadLanguage(), LanguagePreference.system);

      await store.saveLanguage(LanguagePreference.malayalam);
      final again = SharedPrefsSettingsStore(
        await SharedPreferences.getInstance(),
      );
      expect(await again.loadLanguage(), LanguagePreference.malayalam);
      expect(
        await again.loadTheme(),
        ThemePreference.system,
        reason: 'theme and language are stored separately',
      );
    });
  });

  group('platform-backed use cases never throw', () {
    test('app info is null when the platform fails', () async {
      expect(await GetAppInfo(_BrokenSource())(), isNull);
    });

    test('opening system settings reports false when it fails', () async {
      expect(await OpenSystemSettings(_BrokenSource())(), isFalse);
    });

    test('AppInfo label includes the build number when known', () {
      expect(
        const AppInfo(version: '1.0.0', buildNumber: '1').label,
        '1.0.0 (build 1)',
      );
      expect(const AppInfo(version: '1.0.0', buildNumber: '').label, '1.0.0');
    });
  });

  group('MethodChannelSystemSettings', () {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

    tearDown(
      () => messenger.setMockMethodCallHandler(
        MethodChannelSystemSettings.channel,
        null,
      ),
    );

    test('asks the platform to open the app settings page', () async {
      final calls = <String>[];
      messenger.setMockMethodCallHandler(MethodChannelSystemSettings.channel, (
        call,
      ) async {
        calls.add(call.method);
        return true;
      });

      expect(await const MethodChannelSystemSettings().openAppSettings(), true);
      expect(calls, ['openAppSettings']);
    });

    test('reports false when the platform has no handler', () async {
      expect(
        await const MethodChannelSystemSettings().openAppSettings(),
        isFalse,
      );
    });

    test('reports false when the platform fails', () async {
      messenger.setMockMethodCallHandler(
        MethodChannelSystemSettings.channel,
        (call) async => throw PlatformException(code: 'no-activity'),
      );
      expect(
        await const MethodChannelSystemSettings().openAppSettings(),
        isFalse,
      );
    });
  });
}
