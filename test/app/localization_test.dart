// English and Malayalam: labels, buttons and dates follow the language.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tbd_shuttle_mobile/app/router.dart';
import 'package:tbd_shuttle_mobile/core/domain/service_date.dart';
import 'package:tbd_shuttle_mobile/core/presentation/formatters.dart';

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
