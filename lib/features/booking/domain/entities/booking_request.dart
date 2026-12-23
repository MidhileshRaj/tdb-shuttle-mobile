import 'package:tbd_shuttle_mobile/core/domain/ids.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/passenger_name.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/phone_number.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/seat_count.dart';

/// A validated intent to book seats. Built only from value objects, so an
/// invalid request can't be constructed.
final class BookingRequest {
  const BookingRequest({
    required this.tripId,
    required this.passengerName,
    required this.phone,
    required this.seats,
  });

  final TripId tripId;
  final PassengerName passengerName;
  final PhoneNumber phone;
  final SeatCount seats;

  @override
  bool operator ==(Object other) =>
      other is BookingRequest &&
      other.tripId == tripId &&
      other.passengerName == passengerName &&
      other.phone == phone &&
      other.seats == seats;

  @override
  int get hashCode => Object.hash(tripId, passengerName, phone, seats);
}
