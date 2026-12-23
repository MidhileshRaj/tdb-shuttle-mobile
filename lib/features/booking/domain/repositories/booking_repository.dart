import 'package:tbd_shuttle_mobile/core/domain/ids.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/entities/booking.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/entities/booking_request.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/idempotency_key.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/phone_number.dart';

/// Port to booking storage. Implementations throw only `Failure`s.
abstract interface class BookingRepository {
  /// Books [request]. Sending the same [key] again must never book twice:
  /// the backend answers with the booking the key already made, or with a
  /// `BookingAlreadyPlacedFailure` if the details were changed.
  Future<Booking> createBooking(BookingRequest request, IdempotencyKey key);

  Future<List<Booking>> getBookings(PhoneNumber phone);

  Future<Booking> cancelBooking(BookingId bookingId);
}
