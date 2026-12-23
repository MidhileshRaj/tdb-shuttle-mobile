import 'package:tbd_shuttle_mobile/api/dtos.dart';

/// Contract of the shuttle backend.
///
/// Every method may throw [ApiException]; callers must treat every call as
/// slow and unreliable.
abstract interface class ShuttleApi {
  Future<List<RouteDto>> getRoutes();

  /// Trips on [routeId] departing on the IST calendar day given by the
  /// `year`/`month`/`day` fields of [date] (time and zone are ignored).
  Future<List<TripDto>> getTrips(String routeId, DateTime date);

  Future<BookingDto> createBooking(BookingRequestDto request);

  Future<List<BookingDto>> getBookings(String phone);

  /// Cancels the booking, releases its seats and returns the updated booking.
  Future<BookingDto> cancelBooking(String bookingId);
}
