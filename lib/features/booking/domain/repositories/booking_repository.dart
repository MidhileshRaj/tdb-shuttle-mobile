import 'package:tbd_shuttle_mobile/core/domain/ids.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/entities/booking.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/entities/booking_request.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/phone_number.dart';

/// Port to booking storage. Implementations throw only `Failure`s.
abstract interface class BookingRepository {
  Future<Booking> createBooking(BookingRequest request);

  Future<List<Booking>> getBookings(PhoneNumber phone);

  Future<Booking> cancelBooking(BookingId bookingId);
}
