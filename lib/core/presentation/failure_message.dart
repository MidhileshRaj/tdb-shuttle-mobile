import 'package:tbd_shuttle_mobile/core/domain/failures.dart';
import 'package:tbd_shuttle_mobile/core/presentation/l10n/generated/app_localizations.dart';

/// User-facing text for an error caught in the UI.
///
/// Single place to translate domain failures into words.
String failureMessage(AppLocalizations l10n, Object error) => switch (error) {
  NetworkFailure() => l10n.failureNetwork,
  NotFoundFailure() => l10n.failureNotFound,
  ValidationFailure() => l10n.failureValidation,
  TripDepartedFailure() => l10n.failureTripDeparted,
  InsufficientSeatsFailure(:final remainingSeats) =>
    remainingSeats == 0
        ? l10n.failureBusFull
        : l10n.failureSeatsLeft(remainingSeats),
  BookingAlreadyCancelledFailure() => l10n.failureAlreadyCancelled,
  BookingAlreadyPlacedFailure(:final bookingId, :final seats) =>
    l10n.failureAlreadyPlaced(l10n.seats(seats), bookingId.value),
  UnexpectedFailure() || _ => l10n.failureUnexpected,
};
