/// Domain-level failures.
///
/// The data layer translates every transport/backend error into one of these,
/// so presentation and business logic never depend on how the backend
/// reports problems. The set is sealed so UI code can switch exhaustively.
library;

import 'package:tbd_shuttle_mobile/core/domain/ids.dart';

sealed class Failure implements Exception {
  const Failure(this.message);

  /// Developer-facing detail. User-facing text is produced in presentation.
  final String message;

  /// Whether simply trying the same operation again may succeed.
  bool get isRetryable => false;

  /// Whether the server may still have applied the request.
  ///
  /// True when no answer arrived (or it could not be read): the change may
  /// or may not have been made. False when the server answered with a
  /// rejection, which means it changed nothing.
  bool get outcomeUnknown => false;

  @override
  String toString() => '$runtimeType: $message';
}

/// The request did not complete (offline, timeout, dropped connection).
final class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Network request failed']);

  @override
  bool get isRetryable => true;

  /// The request may have been lost on the way there or the response on
  /// the way back; the client can't tell which.
  @override
  bool get outcomeUnknown => true;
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

/// A retried booking attempt was changed, but the first attempt had already
/// been booked under [bookingId]. Nothing new was booked.
final class BookingAlreadyPlacedFailure extends Failure {
  const BookingAlreadyPlacedFailure({
    required this.bookingId,
    required this.seats,
  }) : super('This booking attempt was already placed');

  final BookingId bookingId;

  /// Seats held by the booking that was already placed.
  final int seats;
}

/// Anything we did not anticipate. Carries the original cause for logging.
final class UnexpectedFailure extends Failure {
  const UnexpectedFailure(super.message, {this.cause});

  final Object? cause;

  /// For example, the server answered but its response could not be read.
  @override
  bool get outcomeUnknown => true;
}
