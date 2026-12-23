// English and Malayalam: labels, buttons and dates follow the language.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tbd_shuttle_mobile/api/mock_seed.dart';
import 'package:tbd_shuttle_mobile/app/app_dependencies.dart';
import 'package:tbd_shuttle_mobile/app/router.dart';
import 'package:tbd_shuttle_mobile/core/domain/service_date.dart';
import 'package:tbd_shuttle_mobile/core/presentation/formatters.dart';
import 'package:tbd_shuttle_mobile/features/booking/presentation/screens/my_bookings_screen.dart';
import 'package:tbd_shuttle_mobile/features/settings/data/shared_prefs_settings_store.dart';
import 'package:tbd_shuttle_mobile/features/settings/domain/entities/language_preference.dart';
import 'package:tbd_shuttle_mobile/features/settings/domain/entities/theme_preference.dart';
import 'package:tbd_shuttle_mobile/features/settings/presentation/screens/settings_screen.dart';
import 'package:tbd_shuttle_mobile/features/settings/presentation/widgets/language_menu_button.dart';
import 'package:tbd_shuttle_mobile/features/trips/data/stores/shared_prefs_trip_selection_store.dart';

import '../helpers/test_app.dart';

void main() {
  final today = ServiceDate(2026, 12, 23);

  void usePhoneLanguage(WidgetTester tester, Locale locale) {
    tester.platformDispatcher.localesTestValue = [locale];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  }

  testWidgets('a phone set to Malayalam shows the app in Malayalam', (
    tester,
  ) async {
    usePhoneLanguage(tester, const Locale('ml', 'IN'));
    await pumpApp(tester, reliableApi());

    // Tabs, title and section labels.
    expect(find.text(ml.tabFindBus), findsOneWidget);
    expect(find.text(ml.tabMyBookings), findsOneWidget);
    expect(find.text(ml.findShuttleTitle), findsWidgets);
    expect(find.text(ml.sectionRoute), findsOneWidget);
    expect(find.text(en.sectionRoute), findsNothing);

    // Dates: the chips and the heading of the day's buses.
    final format = AppFormat(ml);
    expect(find.text(ml.today), findsOneWidget);
    expect(find.text(ml.tomorrow), findsOneWidget);
    expect(find.text(format.dayLabel(today.addDays(3), today)), findsOneWidget);
    expect(
      find.textContaining(format.dateLong(today)),
      findsOneWidget,
      reason: 'the departures heading shows the date in Malayalam',
    );

    // A bus and its button-like status.
    await tester.tap(find.byKey(SeedTrips.tomorrowChip));
    await tester.pumpAndSettle();
    expect(inTile(SeedTrips.tenLeft, ml.tripSeatsLeft(10)), findsOneWidget);
    expect(inTile(SeedTrips.full, ml.tripFull), findsOneWidget);

    // The booking form's labels and button.
    await tester.tap(tripTile(SeedTrips.tenLeft));
    await tester.pumpAndSettle();
    expect(find.text(ml.bookSeatsTitle), findsOneWidget);
    expect(find.text(ml.fullName), findsOneWidget);
    expect(find.text(ml.bookSeatsButton(ml.seats(1))), findsOneWidget);
  });

  testWidgets('a phone in another language gets English', (tester) async {
    usePhoneLanguage(tester, const Locale('fr'));
    await pumpApp(tester, reliableApi());

    expect(find.text(en.tabFindBus), findsOneWidget);
    expect(find.text(en.today), findsOneWidget);
  });

  Future<void> pumpWithStore(
    WidgetTester tester,
    InMemorySettingsStore store,
  ) async {
    await pumpAppWith(
      tester,
      await AppDependencies.load(
        api: reliableApi(),
        selectionStore: InMemoryTripSelectionStore(),
        settingsStore: store,
        clock: testClock,
      ),
    );
  }

  testWidgets('choosing മലയാളം in Settings changes labels, buttons and '
      'dates at once, and is remembered', (tester) async {
    final store = InMemorySettingsStore();
    await pumpWithStore(tester, store);
    await openTab(tester, AppTabs.settings.key);
    expect(find.text(en.settingsTitle), findsWidgets);

    await tester.tap(
      find.byKey(SettingsScreen.languageKey(LanguagePreference.malayalam)),
    );
    await tester.pumpAndSettle();

    expect(store.language, LanguagePreference.malayalam);
    expect(find.text(ml.settingsTitle), findsWidgets);
    expect(find.text(ml.tabFindBus), findsOneWidget);
    expect(find.text(ml.themeDark), findsOneWidget);

    await openTab(tester, AppTabs.find.key);
    expect(find.text(ml.today), findsOneWidget);
    expect(find.textContaining(AppFormat(ml).dateLong(today)), findsOneWidget);

    // And back to English.
    await openTab(tester, AppTabs.settings.key);
    await tester.tap(
      find.byKey(SettingsScreen.languageKey(LanguagePreference.english)),
    );
    await tester.pumpAndSettle();
    expect(find.text(en.tabFindBus), findsOneWidget);
    expect(store.language, LanguagePreference.english);
  });

  testWidgets('the language button in the top bar switches the language '
      'on every tab, and agrees with Settings', (tester) async {
    final store = InMemorySettingsStore();
    await pumpWithStore(tester, store);

    Future<void> choose(LanguagePreference language) async {
      await tester.tap(find.byKey(LanguageMenuButton.buttonKey));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(LanguageMenuButton.optionKey(language)));
      await tester.pumpAndSettle();
    }

    // Find a bus.
    expect(find.byTooltip(en.languageMenuTooltip(en.languageSystem)), findsOne);
    await choose(LanguagePreference.malayalam);
    expect(store.language, LanguagePreference.malayalam);
    expect(find.text(ml.tabFindBus), findsOneWidget);
    expect(find.text(ml.today), findsOneWidget);
    expect(
      find.byTooltip(ml.languageMenuTooltip(ml.languageMalayalam)),
      findsOne,
    );

    // My bookings.
    await openTab(tester, AppTabs.myBookings.key);
    await choose(LanguagePreference.english);
    expect(store.language, LanguagePreference.english);
    expect(find.text(en.findBookingsTitle), findsOneWidget);

    // Settings: its Language section shows the same choice.
    await openTab(tester, AppTabs.settings.key);
    await choose(LanguagePreference.malayalam);
    expect(find.text(ml.sectionAppearance), findsOneWidget);
    final selected = tester.widget<RadioGroup<LanguagePreference>>(
      find.byType(RadioGroup<LanguagePreference>),
    );
    expect(selected.groupValue, LanguagePreference.malayalam);
  });

  testWidgets('place names stay in English in Malayalam', (tester) async {
    usePhoneLanguage(tester, const Locale('ml'));
    await pumpApp(tester, reliableApi());

    // Route chips and the departures heading.
    expect(find.text('Nilakkal → Pamba'), findsOneWidget);
    expect(find.text('Pamba → Nilakkal'), findsOneWidget);
    await tester.tap(find.byKey(SeedTrips.tomorrowChip));
    await tester.pumpAndSettle();
    expect(find.textContaining('Nilakkal → Pamba · '), findsOneWidget);

    // The booking form's summary.
    await tester.tap(tripTile(SeedTrips.tenLeft));
    await tester.pumpAndSettle();
    expect(find.text(ml.bookSeatsTitle), findsOneWidget);
    expect(find.text('Nilakkal → Pamba'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    // My bookings.
    await openTab(tester, AppTabs.myBookings.key);
    await tester.enterText(
      find.byKey(MyBookingsScreen.phoneFieldKey),
      MockSeed.demoPhone,
    );
    await tester.tap(find.byKey(MyBookingsScreen.lookupKey));
    await tester.pumpAndSettle();
    expect(find.text(ml.upcoming), findsOneWidget);
    expect(find.text('Erumely → Pamba'), findsOneWidget);
  });

  testWidgets('a saved language is used from the first frame', (tester) async {
    await pumpWithStore(
      tester,
      InMemorySettingsStore(
        ThemePreference.system,
        LanguagePreference.malayalam,
      ),
    );
    expect(find.text(ml.tabFindBus), findsOneWidget);
    expect(find.text(ml.today), findsOneWidget);
  });

  testWidgets('English chosen in the app wins over a Malayalam phone', (
    tester,
  ) async {
    usePhoneLanguage(tester, const Locale('ml'));
    await pumpWithStore(
      tester,
      InMemorySettingsStore(ThemePreference.system, LanguagePreference.english),
    );
    expect(find.text(en.tabFindBus), findsOneWidget);
  });

  testWidgets('every tab is translated', (tester) async {
    usePhoneLanguage(tester, const Locale('ml'));
    await pumpApp(tester, reliableApi());

    await openTab(tester, AppTabs.myBookings.key);
    expect(find.text(ml.findBookingsTitle), findsOneWidget);
    expect(find.text(ml.showBookings), findsOneWidget);

    await openTab(tester, AppTabs.settings.key);
    expect(find.text(ml.sectionAppearance), findsOneWidget);
    expect(find.text(ml.themeDark), findsOneWidget);
    expect(find.text(ml.noPermissionsTitle), findsOneWidget);
  });
}
