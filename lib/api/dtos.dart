/// Wire-format objects of the shuttle API.
///
/// These model what the backend sends and receives, deliberately separate
/// from domain entities: the data layer maps between the two, so a backend
/// contract change never ripples into business logic.
library;

class RouteDto {
  const RouteDto({
    required this.id,
    required this.origin,
    required this.destination,
    required this.distanceKm,
    required this.durationMinutes,
  });

  final String id;
  final String origin;
  final String destination;
  final int distanceKm;
  final int durationMinutes;
}

class TripDto {
  const TripDto({
    required this.id,
    required this.routeId,
    required this.departureUtc,
    required this.capacity,
    required this.remainingSeats,
  });

  final String id;
  final String routeId;
  final DateTime departureUtc;
  final int capacity;
  final int remainingSeats;

  TripDto copyWith({int? remainingSeats}) => TripDto(
    id: id,
    routeId: routeId,
    departureUtc: departureUtc,
    capacity: capacity,
    remainingSeats: remainingSeats ?? this.remainingSeats,
  );
}

class BookingRequestDto {
  const BookingRequestDto({
    required this.idempotencyKey,
    required this.tripId,
    required this.passengerName,
    required this.phone,
    required this.seats,
  });

  /// Client-generated id of this booking attempt (the `Idempotency-Key`
  /// header of a real HTTP API). Sending the same key again never books
  /// twice: the server answers with the booking it already made.
  final String idempotencyKey;

  final String tripId;
  final String passengerName;

  /// 10-digit Indian mobile number.
  final String phone;
  final int seats;
}

enum BookingStatusDto { confirmed, cancelled }

class BookingDto {
  const BookingDto({
    required this.id,
    required this.tripId,
    required this.routeId,
    required this.origin,
    required this.destination,
    required this.departureUtc,
    required this.passengerName,
    required this.phone,
    required this.seats,
    required this.status,
    required this.createdAtUtc,
  });

  final String id;
  final String tripId;

  /// Route details are denormalised onto the booking, as a real API would,
  /// so "my bookings" can render without extra round trips.
  final String routeId;
  final String origin;
  final String destination;
  final DateTime departureUtc;
  final String passengerName;
  final String phone;
  final int seats;
  final BookingStatusDto status;
  final DateTime createdAtUtc;

  BookingDto copyWith({BookingStatusDto? status}) => BookingDto(
    id: id,
    tripId: tripId,
    routeId: routeId,
    origin: origin,
    destination: destination,
    departureUtc: departureUtc,
    passengerName: passengerName,
    phone: phone,
    seats: seats,
    status: status ?? this.status,
    createdAtUtc: createdAtUtc,
  );
}
