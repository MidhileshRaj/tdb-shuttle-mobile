/// Domain-level failures.
///
/// The data layer translates every transport/backend error into one of these,
/// so presentation and business logic never depend on how the backend
/// reports problems. The set is sealed so UI code can switch exhaustively.
sealed class Failure implements Exception {
  const Failure(this.message);

  /// Developer-facing detail. User-facing text is produced in presentation.
  final String message;

  /// Whether simply trying the same operation again may succeed.
  bool get isRetryable => false;

  @override
  String toString() => '$runtimeType: $message';
}

/// The request did not complete (offline, timeout, dropped connection).
final class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Network request failed']);

  @override
  bool get isRetryable => true;
}

/// The requested route, trip or booking does not exist.
final class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Not found']);
}

/// Input was rejected. [field] names the offending input when known.
final class ValidationFailure extends Failure {
  const ValidationFailure(super.message, {this.field});

  final String? field;
}

/// The trip has already left, so it can't be booked or cancelled.
final class TripDepartedFailure extends Failure {
  const TripDepartedFailure([super.message = 'Trip has already departed']);
}

/// Fewer seats remain than were requested.
final class InsufficientSeatsFailure extends Failure {
  const InsufficientSeatsFailure({required this.remainingSeats})
    : super('Not enough seats remaining');

  final int remainingSeats;
}

/// The booking was cancelled earlier.
final class BookingAlreadyCancelledFailure extends Failure {
  const BookingAlreadyCancelledFailure([
    super.message = 'Booking is already cancelled',
  ]);
}

/// Anything we did not anticipate. Carries the original cause for logging.
final class UnexpectedFailure extends Failure {
  const UnexpectedFailure(super.message, {this.cause});

  final Object? cause;
}
