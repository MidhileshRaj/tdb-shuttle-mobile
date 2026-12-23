import 'package:tbd_shuttle_mobile/core/domain/ids.dart';

/// Whether a trip can currently be booked, and if not, why.
enum TripAvailability { available, full, departed }

/// One scheduled departure on a route with a fixed number of seats.
final class Trip {
  const Trip({
    required this.id,
    required this.routeId,
    required this.departure,
    required this.capacity,
    required this.remainingSeats,
  }) : assert(capacity > 0, 'capacity must be positive'),
       assert(
         remainingSeats >= 0 && remainingSeats <= capacity,
         'remainingSeats must be within 0..capacity',
       );

  final TripId id;
  final RouteId routeId;

  /// Departure instant (UTC). Display in IST via the presentation layer.
  final DateTime departure;
  final int capacity;
  final int remainingSeats;

  int get bookedSeats => capacity - remainingSeats;

  bool get isFull => remainingSeats == 0;

  /// A trip counts as departed from its scheduled departure time onwards.
  bool hasDepartedAt(DateTime now) => !departure.isAfter(now);

  /// Departed takes precedence over full: it is the more permanent reason.
  TripAvailability availabilityAt(DateTime now) {
    if (hasDepartedAt(now)) return TripAvailability.departed;
    if (isFull) return TripAvailability.full;
    return TripAvailability.available;
  }

  /// The most seats one booking may take right now: limited by the seats
  /// left and the per-booking cap. Zero when the trip can't be booked.
  int maxBookableSeats(DateTime now, {required int perBookingLimit}) {
    if (availabilityAt(now) != TripAvailability.available) return 0;
    return remainingSeats < perBookingLimit ? remainingSeats : perBookingLimit;
  }

  Trip withRemainingSeats(int remainingSeats) => Trip(
    id: id,
    routeId: routeId,
    departure: departure,
    capacity: capacity,
    remainingSeats: remainingSeats,
  );

  @override
  bool operator ==(Object other) =>
      other is Trip &&
      other.id == id &&
      other.routeId == routeId &&
      other.departure == departure &&
      other.capacity == capacity &&
      other.remainingSeats == remainingSeats;

  @override
  int get hashCode =>
      Object.hash(id, routeId, departure, capacity, remainingSeats);

  @override
  String toString() =>
      'Trip($id, ${departure.toIso8601String()}, $remainingSeats/$capacity)';
}
