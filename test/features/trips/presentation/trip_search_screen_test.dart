import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tbd_shuttle_mobile/api/dtos.dart';
import 'package:tbd_shuttle_mobile/api/mock_shuttle_api.dart';
import 'package:tbd_shuttle_mobile/app/app.dart';
import 'package:tbd_shuttle_mobile/app/app_dependencies.dart';
import 'package:tbd_shuttle_mobile/core/domain/ids.dart';
import 'package:tbd_shuttle_mobile/core/presentation/widgets/state_views.dart';

import '../../../helpers/test_app.dart';

class _NoTripsApi extends MockShuttleApi {
  _NoTripsApi()
    : super(
        failureRate: 0,
        responseLossRate: 0,
        minLatency: Duration.zero,
        maxLatency: Duration.zero,
        clock: testClock,
      );

  @override
  Future<List<TripDto>> getTrips(String routeId, DateTime date) async =>
      const [];
}

void main() {
  testWidgets('shows loading, then routes and today\'s trips for the '
      'first route', (tester) async {
    await tester.pumpWidget(
      TdbShuttleApp(
        dependencies: AppDependencies(api: reliableApi(), clock: testClock),
      ),
    );
    expect(find.byType(LoadingView), findsWidgets);

    await tester.pumpAndSettle();
    expect(find.text('Nilakkal → Pamba'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Tomorrow'), findsOneWidget);
    expect(tripTile(SeedTrips.departed), findsOneWidget);
  });

  testWidgets('switching route and date shows that selection\'s trips', (
    tester,
  ) async {
    await pumpApp(tester, reliableApi());

    await tester.ensureVisible(find.text('Chengannur → Pamba'));
    await tester.tap(find.text('Chengannur → Pamba'));
    await tester.pumpAndSettle();
    expect(tripTile(TripId('CGN-PMB-20261223-1630')), findsOneWidget);
    expect(tripTile(SeedTrips.departed), findsNothing);

    await tester.tap(find.byKey(SeedTrips.tomorrowChip));
    await tester.pumpAndSettle();
    expect(tripTile(TripId('CGN-PMB-20261224-0430')), findsOneWidget);
  });

  testWidgets('departed and full trips are labelled and cannot be booked', (
    tester,
  ) async {
    await pumpApp(tester, reliableApi());

    expect(inTile(SeedTrips.departed, 'Departed'), findsOneWidget);
    await tester.tap(tripTile(SeedTrips.departed));
    await tester.pumpAndSettle();
    expect(find.text('Book seats'), findsNothing);

    await tester.tap(find.byKey(SeedTrips.tomorrowChip));
    await tester.pumpAndSettle();
    expect(inTile(SeedTrips.full, 'Full'), findsOneWidget);
    await tester.tap(tripTile(SeedTrips.full));
    await tester.pumpAndSettle();
    expect(find.text('Book seats'), findsNothing);
  });

  testWidgets('a failed trip load shows an error and retry recovers', (
    tester,
  ) async {
    final api = reliableApi();
    await pumpApp(tester, api);

    api.failureRate = 1;
    await tester.tap(find.byKey(SeedTrips.tomorrowChip));
    await tester.pumpAndSettle();
    expect(find.textContaining("Couldn't reach the server"), findsOneWidget);
    expect(tripTile(SeedTrips.tenLeft), findsNothing);

    api.failureRate = 0;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(tripTile(SeedTrips.tenLeft), findsOneWidget);
  });

  testWidgets('a day without buses shows an empty state', (tester) async {
    await pumpApp(tester, _NoTripsApi());
    expect(find.text('No buses on this day'), findsOneWidget);
  });

  testWidgets('a failed route load shows an error and retry recovers', (
    tester,
  ) async {
    final api = reliableApi()..failureRate = 1;
    await pumpApp(tester, api);
    expect(find.text('Try again'), findsOneWidget);

    api.failureRate = 0;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Nilakkal → Pamba'), findsOneWidget);
    expect(tripTile(SeedTrips.departed), findsOneWidget);
    expect(find.byType(ErrorView), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
}
