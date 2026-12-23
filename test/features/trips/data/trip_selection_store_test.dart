import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tbd_shuttle_mobile/core/domain/ids.dart';
import 'package:tbd_shuttle_mobile/core/domain/service_date.dart';
import 'package:tbd_shuttle_mobile/features/trips/data/stores/shared_prefs_trip_selection_store.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/entities/trip_selection.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/usecases/restore_trip_selection.dart';

import '../../../helpers/test_app.dart';

void main() {
  final selection = TripSelection(
    RouteId('CGN-PMB'),
    ServiceDate(2026, 12, 27),
  );

  test('a saved selection is read back after a restart', () async {
    SharedPreferences.setMockInitialValues({});
    await SharedPrefsTripSelectionStore(
      await SharedPreferences.getInstance(),
    ).save(selection);

    // A new store instance, as after the app process was killed.
    final reopened = SharedPrefsTripSelectionStore(
      await SharedPreferences.getInstance(),
    );
    expect(await reopened.load(), selection);
  });

  test('corrupted or partial values are ignored, not thrown', () async {
    SharedPreferences.setMockInitialValues({
      SharedPrefsTripSelectionStore.routeKey: 'not a route',
      SharedPrefsTripSelectionStore.dateKey: '2026-02-30',
    });
    final store = SharedPrefsTripSelectionStore(
      await SharedPreferences.getInstance(),
    );
    expect(await store.load(), isNull);

    SharedPreferences.setMockInitialValues({
      SharedPrefsTripSelectionStore.routeKey: 'NLK-PMB',
    });
    expect(
      await SharedPrefsTripSelectionStore(
        await SharedPreferences.getInstance(),
      ).load(),
      isNull,
    );
  });

  group('RestoreTripSelection', () {
    test('keeps a selection inside the booking window', () async {
      final restore = RestoreTripSelection(
        InMemoryTripSelectionStore(selection),
        testClock,
      );
      expect(await restore(), selection);
    });

    test('moves a date that has passed to today, keeping the route', () async {
      final restore = RestoreTripSelection(
        InMemoryTripSelectionStore(
          TripSelection(RouteId('CGN-PMB'), ServiceDate(2026, 12, 20)),
        ),
        testClock,
      );
      expect(
        await restore(),
        TripSelection(RouteId('CGN-PMB'), ServiceDate(2026, 12, 23)),
      );
    });

    test('returns null when nothing was saved', () async {
      expect(
        await RestoreTripSelection(InMemoryTripSelectionStore(), testClock)(),
        isNull,
      );
    });
  });
}
