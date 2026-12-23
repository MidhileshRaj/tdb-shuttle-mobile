// The bottom navigation bar: tabs keep their state, back returns to the
// first tab, the booking form covers the bar, and links still land.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tbd_shuttle_mobile/app/router.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/screens/trip_search_screen.dart';

import '../helpers/test_app.dart';

bool _selected(WidgetTester tester, String key) =>
    tester.widget<ChoiceChip>(find.byKey(ValueKey(key))).selected;

void main() {
  testWidgets('the bar switches tabs, and each tab keeps its state', (
    tester,
  ) async {
    await pumpApp(tester, reliableApi());
    await tester.tap(find.byKey(SeedTrips.tomorrowChip));
    await tester.pumpAndSettle();

    await openTab(tester, AppTabs.settings.key);
    expect(find.text('Appearance'), findsOneWidget);
    expect(find.byType(TripSearchScreen), findsNothing);

    await openTab(tester, AppTabs.find.key);
    expect(find.byType(TripSearchScreen), findsOneWidget);
    expect(_selected(tester, 'date-2026-12-24'), isTrue);
  });

  testWidgets('back on another tab returns to Find a bus', (tester) async {
    await pumpApp(tester, reliableApi());
    await openTab(tester, AppTabs.settings.key);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(TripSearchScreen), findsOneWidget);
    final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(bar.selectedIndex, 0);
  });

  testWidgets('the booking form opens full screen, above the bar', (
    tester,
  ) async {
    await pumpApp(tester, reliableApi());
    await tester.tap(find.byKey(SeedTrips.tomorrowChip));
    await tester.pumpAndSettle();
    await tester.tap(tripTile(SeedTrips.tenLeft));
    await tester.pumpAndSettle();

    expect(find.text('Book seats'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('a deep link opened on another tab shows Find a bus with the '
      'linked buses', (tester) async {
    await pumpApp(tester, reliableApi());
    await openTab(tester, AppTabs.settings.key);

    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      'flutter/navigation',
      const JSONMethodCodec().encodeMethodCall(
        const MethodCall('pushRouteInformation', {
          'location': 'tdbshuttle://trips?route=CGN-PMB&date=2026-12-27',
          'state': null,
        }),
      ),
      (_) {},
    );
    await tester.pumpAndSettle();

    expect(find.byType(TripSearchScreen), findsOneWidget);
    expect(_selected(tester, 'route-CGN-PMB'), isTrue);
    expect(_selected(tester, 'date-2026-12-27'), isTrue);
  });
}
