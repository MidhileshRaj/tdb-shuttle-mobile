// P2 end to end through the real app: deep links (cold and warm start),
// restoring the selection after a restart, system back, and stale responses.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tbd_shuttle_mobile/api/dtos.dart';
import 'package:tbd_shuttle_mobile/api/mock_shuttle_api.dart';
import 'package:tbd_shuttle_mobile/app/app.dart';
import 'package:tbd_shuttle_mobile/app/app_dependencies.dart';
import 'package:tbd_shuttle_mobile/core/domain/ids.dart';
import 'package:tbd_shuttle_mobile/core/domain/service_date.dart';
import 'package:tbd_shuttle_mobile/features/trips/data/stores/shared_prefs_trip_selection_store.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/entities/trip_selection.dart';

import '../../../helpers/test_app.dart';

const _link = 'tdbshuttle://trips?route=CGN-PMB&date=2026-12-27';

/// What Android/iOS send when the app receives a link while running.
Future<void> _sendDeepLink(WidgetTester tester, String uri) async {
  final message = const JSONMethodCodec().encodeMethodCall(
    MethodCall('pushRouteInformation', {'location': uri, 'state': null}),
  );
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    'flutter/navigation',
    message,
    (_) {},
  );
}

bool _chipSelected(WidgetTester tester, String key) =>
    tester.widget<ChoiceChip>(find.byKey(ValueKey(key))).selected;

void _expectSelection(WidgetTester tester, String route, String date) {
  expect(_chipSelected(tester, 'route-$route'), isTrue, reason: route);
  expect(_chipSelected(tester, 'date-$date'), isTrue, reason: date);
}

void _useTallSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(900, 4200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Mock server whose trip responses take a different time per route.
class _SlowRouteApi extends MockShuttleApi {
  _SlowRouteApi(this.delays)
    : super(
        failureRate: 0,
        responseLossRate: 0,
        minLatency: Duration.zero,
        maxLatency: Duration.zero,
        clock: testClock,
      );

  final Map<String, Duration> delays;

  @override
  Future<List<TripDto>> getTrips(String routeId, DateTime date) async {
    await Future<void>.delayed(delays[routeId] ?? Duration.zero);
    return super.getTrips(routeId, date);
  }
}

void main() {
  testWidgets('a deep link received while running shows that route and date', (
    tester,
  ) async {
    await pumpApp(tester, reliableApi());
    _expectSelection(tester, 'NLK-PMB', '2026-12-23');

    await _sendDeepLink(tester, _link);
    await tester.pumpAndSettle();

    _expectSelection(tester, 'CGN-PMB', '2026-12-27');
    expect(tripTile(TripId('CGN-PMB-20261227-0430')), findsOneWidget);
    expect(find.textContaining('Sunday, 27 December'), findsOneWidget);
  });

  testWidgets('a deep link that starts the app shows that route and date', (
    tester,
  ) async {
    tester.binding.platformDispatcher.defaultRouteNameTestValue = _link;
    addTearDown(
      tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
    );

    await pumpApp(tester, reliableApi());

    _expectSelection(tester, 'CGN-PMB', '2026-12-27');
    expect(tripTile(TripId('CGN-PMB-20261227-0430')), findsOneWidget);
  });

  testWidgets('the linked route chip is scrolled into view on a phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2280);
    tester.view.devicePixelRatio = 2.75; // ~393 x 829 dp
    addTearDown(tester.view.reset);
    tester.binding.platformDispatcher.defaultRouteNameTestValue = _link;
    addTearDown(
      tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
    );

    await tester.pumpWidget(
      TdbShuttleApp(
        dependencies: AppDependencies(api: reliableApi(), clock: testClock),
      ),
    );
    await tester.pumpAndSettle();

    final screenWidth =
        tester.view.physicalSize.width / tester.view.devicePixelRatio;
    for (final key in ['route-CGN-PMB', 'date-2026-12-27']) {
      final chip = tester.getRect(find.byKey(ValueKey(key)));
      expect(chip.left, greaterThanOrEqualTo(0), reason: key);
      expect(chip.right, lessThanOrEqualTo(screenWidth), reason: key);
    }
  });

  testWidgets('opening the same link again after moving away re-applies it', (
    tester,
  ) async {
    await pumpApp(tester, reliableApi());
    await _sendDeepLink(tester, _link);
    await tester.pumpAndSettle();
    // The strip centred the linked date, so tomorrow may be off-screen.
    await tester.ensureVisible(find.byKey(SeedTrips.tomorrowChip));
    await tester.tap(find.byKey(SeedTrips.tomorrowChip));
    await tester.pumpAndSettle();
    _expectSelection(tester, 'CGN-PMB', '2026-12-24');

    await _sendDeepLink(tester, _link);
    await tester.pumpAndSettle();
    _expectSelection(tester, 'CGN-PMB', '2026-12-27');
  });

  testWidgets('a link with a past date shows today and says why', (
    tester,
  ) async {
    await pumpApp(tester, reliableApi());
    await _sendDeepLink(
      tester,
      'tdbshuttle://trips?route=ERM-PMB&date=2026-12-01',
    );
    await tester.pumpAndSettle();

    _expectSelection(tester, 'ERM-PMB', '2026-12-23');
    expect(find.textContaining('date has passed'), findsOneWidget);
  });

  testWidgets('the selected route and date survive closing and reopening', (
    tester,
  ) async {
    _useTallSurface(tester);
    final store = InMemoryTripSelectionStore();

    // First run: the pilgrim picks Erumely, two days ahead.
    await tester.pumpWidget(
      TdbShuttleApp(
        dependencies: await AppDependencies.load(
          api: reliableApi(),
          selectionStore: store,
          clock: testClock,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Erumely → Pamba'));
    await tester.tap(find.text('Erumely → Pamba'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('date-2026-12-25')));
    await tester.pumpAndSettle();
    expect(
      store.saved,
      TripSelection(RouteId('ERM-PMB'), ServiceDate(2026, 12, 25)),
    );

    // The app is killed; a new process starts from the same storage.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      TdbShuttleApp(
        dependencies: await AppDependencies.load(
          api: reliableApi(),
          selectionStore: store,
          clock: testClock,
        ),
      ),
    );
    await tester.pumpAndSettle();

    _expectSelection(tester, 'ERM-PMB', '2026-12-25');
    expect(tripTile(TripId('ERM-PMB-20261225-0500')), findsOneWidget);
  });

  testWidgets('system back returns to the previous selection', (tester) async {
    await pumpApp(tester, reliableApi());

    await tester.ensureVisible(find.text('Chengannur → Pamba'));
    await tester.tap(find.text('Chengannur → Pamba'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(SeedTrips.tomorrowChip));
    await tester.pumpAndSettle();
    _expectSelection(tester, 'CGN-PMB', '2026-12-24');

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    _expectSelection(tester, 'CGN-PMB', '2026-12-23');

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    _expectSelection(tester, 'NLK-PMB', '2026-12-23');
    expect(tripTile(SeedTrips.departed), findsOneWidget);
  });

  testWidgets(
    'system back after a deep link returns to the selection before it',
    (tester) async {
      await pumpApp(tester, reliableApi());
      await tester.tap(find.byKey(SeedTrips.tomorrowChip));
      await tester.pumpAndSettle();
      _expectSelection(tester, 'NLK-PMB', '2026-12-24');

      await _sendDeepLink(tester, _link);
      await tester.pumpAndSettle();
      _expectSelection(tester, 'CGN-PMB', '2026-12-27');

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      _expectSelection(tester, 'NLK-PMB', '2026-12-24');
      expect(tripTile(SeedTrips.tenLeft), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      _expectSelection(tester, 'NLK-PMB', '2026-12-23');
    },
  );

  testWidgets('system back after a deep link from the booking form returns to '
      'the selection before it', (tester) async {
    await pumpApp(tester, reliableApi());
    await tester.tap(find.byKey(SeedTrips.tomorrowChip));
    await tester.pumpAndSettle();
    await tester.tap(tripTile(SeedTrips.tenLeft));
    await tester.pumpAndSettle();
    expect(find.text('Book seats'), findsOneWidget);

    await _sendDeepLink(tester, _link);
    await tester.pumpAndSettle();
    expect(find.text('Book seats'), findsNothing);
    _expectSelection(tester, 'CGN-PMB', '2026-12-27');

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    _expectSelection(tester, 'NLK-PMB', '2026-12-24');
  });

  testWidgets('system back after a link that starts the app returns to the '
      'restored selection', (tester) async {
    tester.binding.platformDispatcher.defaultRouteNameTestValue = _link;
    addTearDown(
      tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
    );
    final store = InMemoryTripSelectionStore(
      TripSelection(RouteId('ERM-PMB'), ServiceDate(2026, 12, 25)),
    );

    await tester.pumpWidget(
      TdbShuttleApp(
        dependencies: await AppDependencies.load(
          api: reliableApi(),
          selectionStore: store,
          clock: testClock,
        ),
      ),
    );
    await tester.pumpAndSettle();
    _expectSelection(tester, 'CGN-PMB', '2026-12-27');

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    _expectSelection(tester, 'ERM-PMB', '2026-12-25');
  });

  testWidgets('system back from the booking form returns to the same list', (
    tester,
  ) async {
    await pumpApp(tester, reliableApi());
    await tester.tap(find.byKey(SeedTrips.tomorrowChip));
    await tester.pumpAndSettle();
    await tester.tap(tripTile(SeedTrips.tenLeft));
    await tester.pumpAndSettle();
    expect(find.text('Book seats'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Book seats'), findsNothing);
    _expectSelection(tester, 'NLK-PMB', '2026-12-24');
  });

  testWidgets('a slow response for a selection already left is never shown', (
    tester,
  ) async {
    _useTallSurface(tester);
    final api = _SlowRouteApi({
      'NLK-PMB': const Duration(seconds: 3), // the first selection is slow
      'CGN-PMB': const Duration(milliseconds: 200),
    });
    await tester.pumpWidget(
      TdbShuttleApp(
        dependencies: AppDependencies(api: api, clock: testClock),
      ),
    );
    // Routes load (no delay); the Nilakkal trips request starts (slow).
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Chengannur → Pamba'), findsOneWidget);

    await tester.ensureVisible(find.text('Chengannur → Pamba'));
    await tester.tap(find.text('Chengannur → Pamba'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    expect(tripTile(TripId('CGN-PMB-20261223-1630')), findsOneWidget);

    // The Nilakkal response finally arrives, after the newer one.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    _expectSelection(tester, 'CGN-PMB', '2026-12-23');
    expect(tripTile(TripId('CGN-PMB-20261223-1630')), findsOneWidget);
    expect(tripTile(SeedTrips.departed), findsNothing);
  });
}
