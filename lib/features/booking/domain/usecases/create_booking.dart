import 'package:tbd_shuttle_mobile/core/domain/failures.dart';
import 'package:tbd_shuttle_mobile/core/domain/ids.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/entities/booking.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/entities/booking_request.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/repositories/booking_repository.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/idempotency_key.dart';

/// Books seats so that retries never book twice.
///
/// Every attempt is sent with an [IdempotencyKey]. The key for a trip is
/// kept until the outcome of the attempt is known:
///
/// - **Booked:** the key is dropped; booking the same bus again later is a
///   new booking.
/// - **Rejected by the server** (seats gone, bus left, invalid details,
///   already placed): the key is dropped. The server answered, so it either
///   changed nothing or has told us what it already booked.
/// - **No answer** (network error, timeout, unreadable response): the key
///   is kept. The next attempt for this trip re-sends it, so if the first
///   attempt did reach the server, the retry gets that booking back instead
///   of a second one. If the pilgrim changed the details meanwhile, the
///   server reports the booking already placed
///   ([BookingAlreadyPlacedFailure]) rather than booking again.
///
/// One instance serves the whole app session (see `BookingModule`), so an
/// unanswered attempt is remembered even if the booking form is closed and
/// opened again.
final class CreateBooking {
  CreateBooking(this._repository, {IdempotencyKey Function()? newKey})
    : _newKey = newKey ?? IdempotencyKey.generate;

  final BookingRepository _repository;
  final IdempotencyKey Function() _newKey;

  /// Trips whose last attempt got no answer, and the key it was sent with.
  final Map<TripId, IdempotencyKey> _unanswered = {};

  Future<Booking> call(BookingRequest request) async {
    final tripId = request.tripId;
    final key = _unanswered.putIfAbsent(tripId, _newKey);
    try {
      final booking = await _repository.createBooking(request, key);
      _forget(tripId, key);
      return booking;
    } on Failure catch (failure) {
      if (!failure.outcomeUnknown) _forget(tripId, key);
      rethrow;
    }
  }

  void _forget(TripId tripId, IdempotencyKey key) {
    if (_unanswered[tripId] == key) _unanswered.remove(tripId);
  }
}
