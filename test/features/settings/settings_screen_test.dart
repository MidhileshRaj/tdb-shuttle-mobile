// Settings end to end: theme, the saved mobile number, permissions, About.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tbd_shuttle_mobile/app/app_dependencies.dart';
import 'package:tbd_shuttle_mobile/app/router.dart';
import 'package:tbd_shuttle_mobile/features/booking/data/stores/shared_prefs_saved_phone_store.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/entities/saved_phone.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/phone_number.dart';
import 'package:tbd_shuttle_mobile/features/booking/presentation/screens/booking_screen.dart';
import 'package:tbd_shuttle_mobile/features/settings/data/shared_prefs_settings_store.dart';
import 'package:tbd_shuttle_mobile/features/settings/domain/entities/app_info.dart';
import 'package:tbd_shuttle_mobile/features/settings/domain/entities/theme_preference.dart';
import 'package:tbd_shuttle_mobile/features/settings/domain/repositories/settings_ports.dart';
import 'package:tbd_shuttle_mobile/features/settings/presentation/screens/settings_screen.dart';
import 'package:tbd_shuttle_mobile/features/trips/data/stores/shared_prefs_trip_selection_store.dart';

import '../../helpers/test_app.dart';

final _phone = PhoneNumber('9123456789');

class _FakeSystemSettings implements SystemSettings {
  _FakeSystemSettings({required this.opens});

  final bool opens;
  int calls = 0;

  @override
  Future<bool> openAppSettings() async {
    calls++;
    return opens;
  }
}

class _FixedAppInfo implements AppInfoSource {
  @override
  Future<AppInfo?> load() async =>
      const AppInfo(version: '1.0.0', buildNumber: '1');
}

void main() {
  late InMemorySettingsStore settingsStore;
  late InMemorySavedPhoneStore phoneStore;

  setUp(() {
    settingsStore = InMemorySettingsStore();
    phoneStore = InMemorySavedPhoneStore();
  });

  Future<void> openSettings(
    WidgetTester tester, {
    SystemSettings? systemSettings,
  }) async {
    final deps = await AppDependencies.load(
      api: reliableApi(),
      selectionStore: InMemoryTripSelectionStore(),
      savedPhoneStore: phoneStore,
      settingsStore: settingsStore,
      appInfoSource: _FixedAppInfo(),
      systemSettings: systemSettings,
      clock: testClock,
    );
    await pumpAppWith(tester, deps);
    await openTab(tester, AppTabs.settings.key);
  }

  ThemeMode themeMode(WidgetTester tester) =>
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode!;

  testWidgets('choosing Dark switches the app to dark and is remembered', (
    tester,
  ) async {
    await openSettings(tester);
    expect(themeMode(tester), ThemeMode.system);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(themeMode(tester), ThemeMode.dark);
    expect(
      Theme.of(tester.element(find.text('Appearance'))).brightness,
      Brightness.dark,
    );
    expect(settingsStore.theme, ThemePreference.dark);
  });

  testWidgets('a saved theme is applied from the first frame', (tester) async {
    settingsStore.theme = ThemePreference.light;
    await openSettings(tester);
    expect(themeMode(tester), ThemeMode.light);
  });

  testWidgets('the number used to book is remembered, fills in the next '
      'form, and can be forgotten', (tester) async {
    await openSettings(tester);
    expect(find.text('Saved number'), findsNothing);

    // Book once from the Find tab.
    await openTab(tester, AppTabs.find.key);
    await tester.tap(find.byKey(SeedTrips.tomorrowChip));
    await tester.pumpAndSettle();
    await tester.tap(tripTile(SeedTrips.tenLeft));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(BookingFormKeys.name), 'Ravi Kumar');
    await tester.enterText(find.byKey(BookingFormKeys.phone), '9123456789');
    await tester.tap(find.byKey(BookingFormKeys.submit));
    await tester.pumpAndSettle();
    expect(phoneStore.saved.phone, _phone);

    // The next form starts with it.
    await tester.tap(tripTile(SeedTrips.tenLeft));
    await tester.pumpAndSettle();
    expect(find.text('91234 56789'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await openTab(tester, AppTabs.settings.key);
    expect(find.text('91234 56789'), findsOneWidget);
    await tester.tap(find.byKey(SettingsScreen.forgetPhoneKey));
    await tester.pumpAndSettle();

    expect(find.text('Saved number'), findsNothing);
    expect(find.textContaining('was removed from this phone'), findsOneWidget);
    expect(phoneStore.saved, SavedPhone.initial);
  });

  testWidgets('turning off "Remember my mobile number" forgets it', (
    tester,
  ) async {
    phoneStore.saved = SavedPhone(phone: _phone);
    await openSettings(tester);
    expect(find.text('91234 56789'), findsOneWidget);

    await tester.tap(find.byKey(SettingsScreen.rememberPhoneKey));
    await tester.pumpAndSettle();

    expect(find.text('Saved number'), findsNothing);
    expect(phoneStore.saved, const SavedPhone(remember: false));
  });

  testWidgets('permissions: none are used, and phone settings can be opened', (
    tester,
  ) async {
    final system = _FakeSystemSettings(opens: true);
    await openSettings(tester, systemSettings: system);

    expect(find.text('No permissions needed'), findsOneWidget);
    expect(find.text('Not used'), findsNWidgets(4));

    await tester.tap(find.byKey(SettingsScreen.systemSettingsKey));
    await tester.pumpAndSettle();
    expect(system.calls, 1);
    expect(find.text(SettingsScreen.systemSettingsFailed), findsNothing);
  });

  testWidgets('says so when phone settings cannot be opened', (tester) async {
    await openSettings(
      tester,
      systemSettings: _FakeSystemSettings(opens: false),
    );

    await tester.tap(find.byKey(SettingsScreen.systemSettingsKey));
    await tester.pumpAndSettle();
    expect(find.text(SettingsScreen.systemSettingsFailed), findsOneWidget);
  });

  testWidgets('About shows the version and opens the licences', (
    tester,
  ) async {
    await openSettings(tester);
    expect(find.text('1.0.0 (build 1)'), findsOneWidget);
    expect(find.textContaining('IST'), findsOneWidget);

    await tester.tap(find.byKey(SettingsScreen.licencesKey));
    await tester.pumpAndSettle();
    expect(find.byType(LicensePage), findsOneWidget);
  });
}
