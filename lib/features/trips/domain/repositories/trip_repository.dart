import 'package:tbd_shuttle_mobile/core/domain/ids.dart';
import 'package:tbd_shuttle_mobile/core/domain/service_date.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/entities/shuttle_route.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/entities/trip.dart';

/// Port to the route/trip catalogue. Implementations throw only `Failure`s.
abstract interface class TripRepository {
  Future<List<ShuttleRoute>> getRoutes();

  Future<List<Trip>> getTrips(RouteId routeId, ServiceDate date);
}
