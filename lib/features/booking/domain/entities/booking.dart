import 'package:tbd_shuttle_mobile/core/domain/ids.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/passenger_name.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/phone_number.dart';

enum BookingStatus { confirmed, cancelled }

/// Why a booking can't be cancelled.
enum CancellationBlocker { alreadyCancelled, departed }

final class Booking {
  const Booking({
    required this.id,
    required this.tripId,
    required this.routeId,
    required this.origin,
    required this.destination,
    required this.departure,
    required this.passengerName,
    required this.phone,
    required this.seats,
    required this.status,
    required this.createdAt,
  });

  final BookingId id;
  final TripId tripId;
  final RouteId routeId;
  final String origin;
  final String destination;

  /// Departure instant (UTC) of the booked trip.
  final DateTime departure;
  final PassengerName passengerName;
  final PhoneNumber phone;
  final int seats;
  final BookingStatus status;
  final DateTime createdAt;

  bool get isCancelled => status == BookingStatus.cancelled;

  bool hasDepartedAt(DateTime now) => !departure.isAfter(now);

  /// Null when the booking may be cancelled at [now]; otherwise the reason.
  CancellationBlocker? cancellationBlockerAt(DateTime now) {
    if (isCancelled) return CancellationBlocker.alreadyCancelled;
    if (hasDepartedAt(now)) return CancellationBlocker.departed;
    return null;
  }

  bool canCancelAt(DateTime now) => cancellationBlockerAt(now) == null;

  Booking copyWith({BookingStatus? status}) => Booking(
    id: id,
    tripId: tripId,
    routeId: routeId,
    origin: origin,
    destination: destination,
    departure: departure,
    passengerName: passengerName,
    phone: phone,
    seats: seats,
    status: status ?? this.status,
    createdAt: createdAt,
  );

  @override
  bool operator ==(Object other) =>
      other is Booking &&
      other.id == id &&
      other.tripId == tripId &&
      other.routeId == routeId &&
      other.origin == origin &&
      other.destination == destination &&
      other.departure == departure &&
      other.passengerName == passengerName &&
      other.phone == phone &&
      other.seats == seats &&
      other.status == status &&
      other.createdAt == createdAt;

  @override
  int get hashCode => Object.hash(
    id,
    tripId,
    routeId,
    origin,
    destination,
    departure,
    passengerName,
    phone,
    seats,
    status,
    createdAt,
  );

  @override
  String toString() => 'Booking($id, $tripId, $seats seats, ${status.name})';
}
