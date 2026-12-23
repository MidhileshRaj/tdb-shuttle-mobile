import 'package:tbd_shuttle_mobile/api/shuttle_api.dart';
import 'package:tbd_shuttle_mobile/core/domain/clock.dart';
import 'package:tbd_shuttle_mobile/features/trips/data/repositories/trip_repository_impl.dart';
import 'package:tbd_shuttle_mobile/features/trips/data/stores/shared_prefs_trip_selection_store.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/repositories/trip_repository.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/repositories/trip_selection_store.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/usecases/get_routes.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/usecases/get_trips.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/usecases/restore_trip_selection.dart';

/// Composition root of the trips feature: the only place that binds the data
/// implementations to the domain ports. Presentation receives use cases from
/// this module and never touches `data/` directly.
final class TripsModule {
  TripsModule(
    ShuttleApi api, {
    required Clock clock,
    TripSelectionStore? selectionStore,
  }) : this.withRepository(
         TripRepositoryImpl(api),
         clock: clock,
         selectionStore: selectionStore,
       );

  /// For tests that substitute the repository.
  TripsModule.withRepository(
    TripRepository repository, {
    required Clock clock,
    TripSelectionStore? selectionStore,
  }) : this._(
         repository,
         clock,
         selectionStore ?? InMemoryTripSelectionStore(),
       );

  TripsModule._(
    TripRepository repository,
    Clock clock,
    TripSelectionStore store,
  ) : getRoutes = GetRoutes(repository),
      getTrips = GetTrips(repository),
      restoreSelection = RestoreTripSelection(store, clock),
      saveSelection = SaveTripSelection(store);

  final GetRoutes getRoutes;
  final GetTrips getTrips;
  final RestoreTripSelection restoreSelection;
  final SaveTripSelection saveSelection;
}
