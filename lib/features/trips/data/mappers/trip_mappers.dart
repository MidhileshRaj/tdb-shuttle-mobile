import 'package:tbd_shuttle_mobile/api/dtos.dart';
import 'package:tbd_shuttle_mobile/core/domain/ids.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/entities/shuttle_route.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/entities/trip.dart';

extension RouteDtoMapper on RouteDto {
  ShuttleRoute toDomain() => ShuttleRoute(
    id: RouteId(id),
    origin: origin,
    destination: destination,
    distanceKm: distanceKm,
    typicalDuration: Duration(minutes: durationMinutes),
  );
}

extension TripDtoMapper on TripDto {
  /// Clamps seat counts so a misbehaving backend can't break entity
  /// invariants (e.g. negative remaining seats).
  Trip toDomain() => Trip(
    id: TripId(id),
    routeId: RouteId(routeId),
    departure: departureUtc.toUtc(),
    capacity: capacity,
    remainingSeats: remainingSeats.clamp(0, capacity),
  );
}
