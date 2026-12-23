import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tbd_shuttle_mobile/api/mock_shuttle_api.dart';
import 'package:tbd_shuttle_mobile/app/app.dart';
import 'package:tbd_shuttle_mobile/app/app_dependencies.dart';
import 'package:tbd_shuttle_mobile/core/domain/ids.dart';
import 'package:tbd_shuttle_mobile/core/presentation/l10n/l10n.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/widgets/trip_tile.dart';

/// Fixed "now" for UI tests: 2026-12-23 12:00 IST.
final DateTime testNow = DateTime.utc(2026, 12, 23, 6, 30);
DateTime testClock() => testNow;

/// The app's strings, for expectations (tests run in English by default).
final AppLocalizations en = lookupAppLocalizations(const Locale('en'));
final AppLocalizations ml = lookupAppLocalizations(const Locale('ml'));

/// Zero latency, zero failures; tests flip `failureRate` when needed.
MockShuttleApi reliableApi() => MockShuttleApi.reliable(clock: testClock);

/// Seeded trip ids relative to [testNow] (see `MockSeed`).
abstract final class SeedTrips {
  /// Tomorrow 20:00 IST on Nilakkal → Pamba: exactly 10 seats left.
  static final tenLeft = TripId('NLK-PMB-20261224-2000');

  /// Tomorrow 21:00 IST on Nilakkal → Pamba: full.
  static final full = TripId('NLK-PMB-20261224-2100');

  /// Today 04:00 IST on Nilakkal → Pamba: departed at test time.
  static final departed = TripId('NLK-PMB-20261223-0400');

  static const tomorrowChip = ValueKey('date-2026-12-24');
}

Finder tripTile(TripId id) => find.byKey(TripTile.keyFor(id));

Finder inTile(TripId id, String text) =>
    find.descendant(of: tripTile(id), matching: find.text(text));

/// Pumps the whole app on a tall surface so every trip is on screen.
Future<void> pumpApp(WidgetTester tester, MockShuttleApi api) =>
    pumpAppWith(tester, AppDependencies(api: api, clock: testClock));

/// Like [pumpApp], with a graph the test built (saved data, fakes).
Future<void> pumpAppWith(
  WidgetTester tester,
  AppDependencies dependencies,
) async {
  tester.view.physicalSize = const Size(900, 4200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(TdbShuttleApp(dependencies: dependencies));
  await tester.pumpAndSettle();
}

/// Taps a bottom navigation tab.
Future<void> openTab(WidgetTester tester, Key tab) async {
  await tester.tap(find.byKey(tab));
  await tester.pumpAndSettle();
}
