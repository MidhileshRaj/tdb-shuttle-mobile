import 'package:shared_preferences/shared_preferences.dart';
import 'package:tbd_shuttle_mobile/api/mock_shuttle_api.dart';
import 'package:tbd_shuttle_mobile/api/shuttle_api.dart';
import 'package:tbd_shuttle_mobile/core/domain/clock.dart';
import 'package:tbd_shuttle_mobile/features/booking/booking_dependencies.dart';
import 'package:tbd_shuttle_mobile/features/trips/data/stores/shared_prefs_trip_selection_store.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/entities/trip_selection.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/repositories/trip_selection_store.dart';
import 'package:tbd_shuttle_mobile/features/trips/trips_dependencies.dart';

/// Application composition root: builds the object graph once at startup.
///
/// Swapping the mock for a real HTTP client means passing a different
/// [ShuttleApi] here; domain, blocs and widgets are unaffected.
final class AppDependencies {
  /// Synchronous graph with an in-memory selection store (tests).
  AppDependencies({
    required ShuttleApi api,
    Clock clock = DateTime.now,
    TripSelection? restoredSelection,
  }) : this._(api, clock, TripsModule(api, clock: clock), restoredSelection);

  AppDependencies._(this.api, this.clock, this.trips, this.restoredSelection)
    : booking = BookingModule(api, clock);

  /// Builds the graph and restores the last selection before the first
  /// frame, so a deep link handled at startup always wins over it.
  static Future<AppDependencies> load({
    required ShuttleApi api,
    required TripSelectionStore selectionStore,
    Clock clock = DateTime.now,
  }) async {
    final trips = TripsModule(
      api,
      clock: clock,
      selectionStore: selectionStore,
    );
    final restored = await trips.restoreSelection();
    return AppDependencies._(api, clock, trips, restored);
  }

  /// Production wiring: mock backend (latency, 20% of requests and 10% of
  /// responses lost) and shared_preferences for the saved selection.
  static Future<AppDependencies> mock() async {
    final prefs = await SharedPreferences.getInstance();
    return load(
      api: MockShuttleApi(),
      selectionStore: SharedPrefsTripSelectionStore(prefs),
    );
  }

  final ShuttleApi api;
  final Clock clock;
  final TripsModule trips;
  final BookingModule booking;

  /// The selection saved last time, already moved into the booking window.
  final TripSelection? restoredSelection;
}
