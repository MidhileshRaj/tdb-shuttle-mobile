import 'package:tbd_shuttle_mobile/core/domain/failures.dart';

/// User-facing text for an error caught in the UI.
///
/// Single place to translate domain failures into words (localised in P5).
String failureMessage(Object error) => switch (error) {
  NetworkFailure() =>
    "Couldn't reach the server. Check your connection and try again.",
  NotFoundFailure() => "We couldn't find what you were looking for.",
  ValidationFailure() => 'Some details are not valid. Please check the form.',
  TripDepartedFailure() => 'This bus has already departed.',
  InsufficientSeatsFailure(:final remainingSeats) =>
    remainingSeats == 0
        ? 'This bus is now full.'
        : 'Only $remainingSeats seats are left on this bus.',
  BookingAlreadyCancelledFailure() => 'This booking was already cancelled.',
  BookingAlreadyPlacedFailure(:final bookingId, :final seats) =>
    'Your earlier request for $seats ${seats == 1 ? 'seat' : 'seats'} '
        'had already gone through (booking ID $bookingId), so nothing was '
        'booked twice.',
  UnexpectedFailure() || _ => 'Something went wrong. Please try again.',
};
