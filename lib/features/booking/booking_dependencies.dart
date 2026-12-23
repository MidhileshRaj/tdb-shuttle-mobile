import 'package:tbd_shuttle_mobile/api/shuttle_api.dart';
import 'package:tbd_shuttle_mobile/core/domain/clock.dart';
import 'package:tbd_shuttle_mobile/features/booking/data/repositories/booking_repository_impl.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/repositories/booking_repository.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/usecases/cancel_booking.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/usecases/create_booking.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/usecases/get_bookings.dart';

/// Composition root of the booking feature: the only place that binds the
/// data implementation to the domain port.
///
/// Built once per app session: [createBooking] remembers unanswered booking
/// attempts, so it must outlive any single booking screen.
final class BookingModule {
  BookingModule(ShuttleApi api, Clock clock)
    : this.withRepository(BookingRepositoryImpl(api), clock);

  /// For tests that substitute the repository.
  BookingModule.withRepository(BookingRepository repository, Clock clock)
    : createBooking = CreateBooking(repository),
      getBookings = GetBookings(repository),
      cancelBooking = CancelBooking(repository, clock);

  final CreateBooking createBooking;
  final GetBookings getBookings;
  final CancelBooking cancelBooking;
}
