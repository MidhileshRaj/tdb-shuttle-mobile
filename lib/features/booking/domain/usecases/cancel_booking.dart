import 'package:tbd_shuttle_mobile/core/domain/clock.dart';
import 'package:tbd_shuttle_mobile/core/domain/failures.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/entities/booking.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/repositories/booking_repository.dart';

/// Cancels a booking after enforcing the business rules locally, so an
/// impossible cancellation fails fast without a network round trip. The
/// server still re-checks (the client clock may be wrong).
final class CancelBooking {
  const CancelBooking(this._repository, this._clock);

  final BookingRepository _repository;
  final Clock _clock;

  Future<Booking> call(Booking booking) {
    final blocker = booking.cancellationBlockerAt(_clock());
    if (blocker != null) {
      return Future.error(switch (blocker) {
        CancellationBlocker.alreadyCancelled =>
          const BookingAlreadyCancelledFailure(),
        CancellationBlocker.departed => const TripDepartedFailure(),
      });
    }
    return _repository.cancelBooking(booking.id);
  }
}
