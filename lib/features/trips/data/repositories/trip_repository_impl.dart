import 'package:tbd_shuttle_mobile/api/shuttle_api.dart';
import 'package:tbd_shuttle_mobile/core/data/api_call_guard.dart';
import 'package:tbd_shuttle_mobile/core/domain/ids.dart';
import 'package:tbd_shuttle_mobile/core/domain/service_date.dart';
import 'package:tbd_shuttle_mobile/features/trips/data/mappers/trip_mappers.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/entities/shuttle_route.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/entities/trip.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/repositories/trip_repository.dart';

final class TripRepositoryImpl implements TripRepository {
  const TripRepositoryImpl(this._api);

  final ShuttleApi _api;

  @override
  Future<List<ShuttleRoute>> getRoutes() => guardApiCall(() async {
    final dtos = await _api.getRoutes();
    return [for (final dto in dtos) dto.toDomain()];
  });

  @override
  Future<List<Trip>> getTrips(RouteId routeId, ServiceDate date) =>
      guardApiCall(() async {
        final dtos = await _api.getTrips(routeId.value, date.asCalendarDate);
        return [for (final dto in dtos) dto.toDomain()];
      });
}
