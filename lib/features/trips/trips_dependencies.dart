import 'package:tbd_shuttle_mobile/api/shuttle_api.dart';
import 'package:tbd_shuttle_mobile/features/trips/data/repositories/trip_repository_impl.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/repositories/trip_repository.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/usecases/get_routes.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/usecases/get_trips.dart';

/// Composition root of the trips feature: the only place that binds the data
/// implementation to the domain port. Presentation receives use cases from
/// this module and never touches `data/` directly.
final class TripsModule {
  TripsModule(ShuttleApi api) : this.withRepository(TripRepositoryImpl(api));

  /// For tests that substitute the repository.
  TripsModule.withRepository(TripRepository repository)
    : getRoutes = GetRoutes(repository),
      getTrips = GetTrips(repository);

  final GetRoutes getRoutes;
  final GetTrips getTrips;
}
