import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tbd_shuttle_mobile/features/booking/data/stores/shared_prefs_saved_phone_store.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/entities/saved_phone.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/usecases/saved_phone_usecases.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/phone_number.dart';
import 'package:tbd_shuttle_mobile/features/booking/presentation/bloc/saved_phone_bloc.dart';
import 'package:tbd_shuttle_mobile/features/settings/data/shared_prefs_settings_store.dart';
import 'package:tbd_shuttle_mobile/features/settings/domain/entities/app_info.dart';
import 'package:tbd_shuttle_mobile/features/settings/domain/entities/language_preference.dart';
import 'package:tbd_shuttle_mobile/features/settings/domain/entities/theme_preference.dart';
import 'package:tbd_shuttle_mobile/features/settings/domain/repositories/settings_ports.dart';
import 'package:tbd_shuttle_mobile/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:tbd_shuttle_mobile/features/settings/settings_dependencies.dart';

class _AppInfo implements AppInfoSource {
  @override
  Future<AppInfo?> load() async =>
      const AppInfo(version: '2.1.0', buildNumber: '7');
}

class _ClosedSettings implements SystemSettings {
  @override
  Future<bool> openAppSettings() async => false;
}

void main() {
  group('SettingsBloc', () {
    late InMemorySettingsStore store;
    setUp(() => store = InMemorySettingsStore());

    blocTest<SettingsBloc, SettingsState>(
      'starting loads the app version',
      build: () =>
          SettingsBloc(SettingsModule(store: store, appInfoSource: _AppInfo())),
      act: (bloc) => bloc.add(const SettingsStarted()),
      expect: () => [
        const SettingsState(
          appInfo: AppInfo(version: '2.1.0', buildNumber: '7'),
        ),
      ],
    );

    blocTest<SettingsBloc, SettingsState>(
      'a theme change is shown at once and saved',
      build: () => SettingsBloc(SettingsModule(store: store)),
      act: (bloc) => bloc
        ..add(const ThemePreferenceChanged(ThemePreference.dark))
        ..add(const ThemePreferenceChanged(ThemePreference.dark)),
      expect: () => [const SettingsState(theme: ThemePreference.dark)],
      verify: (_) => expect(store.theme, ThemePreference.dark),
    );

    blocTest<SettingsBloc, SettingsState>(
      'a language change is shown at once and saved',
      build: () => SettingsBloc(SettingsModule(store: store)),
      act: (bloc) => bloc
        ..add(const LanguagePreferenceChanged(LanguagePreference.malayalam))
        ..add(const LanguagePreferenceChanged(LanguagePreference.malayalam)),
      expect: () => [
        const SettingsState(language: LanguagePreference.malayalam),
      ],
      verify: (_) => expect(store.language, LanguagePreference.malayalam),
    );

    blocTest<SettingsBloc, SettingsState>(
      'each failure to open phone settings is reported',
      build: () =>
          SettingsBloc(SettingsModule(systemSettings: _ClosedSettings())),
      act: (bloc) => bloc
        ..add(const SystemSettingsRequested())
        ..add(const SystemSettingsRequested()),
      expect: () => [
        const SettingsState(systemSettingsFailures: 1),
        const SettingsState(systemSettingsFailures: 2),
      ],
    );
  });

  group('SavedPhoneBloc', () {
    final phone = PhoneNumber('9123456789');
    late InMemorySavedPhoneStore store;
    setUp(() => store = InMemorySavedPhoneStore());

    SavedPhoneBloc build([SavedPhone initial = SavedPhone.initial]) =>
        SavedPhoneBloc(SaveSavedPhone(store), initial: initial);

    blocTest<SavedPhoneBloc, SavedPhone>(
      'a used number is kept and saved',
      build: build,
      act: (bloc) => bloc.add(SavedPhoneUsed(phone)),
      expect: () => [SavedPhone(phone: phone)],
      verify: (_) => expect(store.saved.phone, phone),
    );

    blocTest<SavedPhoneBloc, SavedPhone>(
      'nothing is kept while remembering is off',
      build: () => build(const SavedPhone(remember: false)),
      act: (bloc) => bloc.add(SavedPhoneUsed(phone)),
      expect: () => <SavedPhone>[],
    );

    blocTest<SavedPhoneBloc, SavedPhone>(
      'switching remembering off forgets the number',
      build: () => build(SavedPhone(phone: phone)),
      act: (bloc) => bloc.add(const SavedPhoneRememberChanged(false)),
      expect: () => [const SavedPhone(remember: false)],
      verify: (_) => expect(store.saved, const SavedPhone(remember: false)),
    );

    blocTest<SavedPhoneBloc, SavedPhone>(
      'forgetting keeps remembering on',
      build: () => build(SavedPhone(phone: phone)),
      act: (bloc) => bloc.add(const SavedPhoneForgotten()),
      expect: () => [SavedPhone.initial],
    );
  });
}
