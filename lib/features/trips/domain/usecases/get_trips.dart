import 'package:tbd_shuttle_mobile/core/domain/ids.dart';
import 'package:tbd_shuttle_mobile/core/domain/service_date.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/entities/trip.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/repositories/trip_repository.dart';

/// Trips for one route on one IST service day, earliest first.
///
/// Defensively re-filters and sorts so the UI never depends on the backend
/// honouring the date or ordering.
final class GetTrips {
  const GetTrips(this._repository);

  final TripRepository _repository;

  Future<List<Trip>> call(RouteId routeId, ServiceDate date) async {
    final trips = await _repository.getTrips(routeId, date);
    return trips
        .where((t) => t.routeId == routeId && date.contains(t.departure))
        .toList()
      ..sort((a, b) => a.departure.compareTo(b.departure));
  }
}
