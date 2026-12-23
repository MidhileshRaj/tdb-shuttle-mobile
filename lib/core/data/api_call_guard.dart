import 'dart:async';

import 'package:tbd_shuttle_mobile/api/api_exception.dart';
import 'package:tbd_shuttle_mobile/core/domain/failures.dart';
import 'package:tbd_shuttle_mobile/core/domain/ids.dart';

/// Runs a backend call and guarantees that only domain [Failure]s escape.
///
/// - [ApiException]s are mapped to the matching [Failure].
/// - Calls exceeding [timeout] become a retryable [NetworkFailure].
/// - Anything else (including mapping errors on malformed data) becomes an
///   [UnexpectedFailure] that keeps the original cause and stack trace.
Future<T> guardApiCall<T>(
  Future<T> Function() call, {
  Duration timeout = const Duration(seconds: 15),
}) async {
  try {
    return await call().timeout(timeout);
  } on ApiException catch (e, stackTrace) {
    Error.throwWithStackTrace(mapApiException(e), stackTrace);
  } on TimeoutException catch (_, stackTrace) {
    Error.throwWithStackTrace(
      const NetworkFailure('Request timed out'),
      stackTrace,
    );
  } on Failure {
    rethrow;
  } catch (e, stackTrace) {
    Error.throwWithStackTrace(
      UnexpectedFailure('Unexpected error: $e', cause: e),
      stackTrace,
    );
  }
}

Failure mapApiException(ApiException e) => switch (e.code) {
  ApiErrorCode.network => NetworkFailure(e.message),
  ApiErrorCode.notFound => NotFoundFailure(e.message),
  ApiErrorCode.badRequest => ValidationFailure(e.message),
  ApiErrorCode.tripDeparted => TripDepartedFailure(e.message),
  ApiErrorCode.insufficientSeats => InsufficientSeatsFailure(
    remainingSeats: switch (e.details['remainingSeats']) {
      final int n => n,
      _ => 0,
    },
  ),
  ApiErrorCode.alreadyCancelled => BookingAlreadyCancelledFailure(e.message),
  ApiErrorCode.idempotencyConflict => switch ((
    e.details['bookingId'],
    e.details['seats'],
  )) {
    (final String id, final int seats) when id.trim().isNotEmpty =>
      BookingAlreadyPlacedFailure(bookingId: BookingId(id), seats: seats),
    // Only a server bug would omit the details; don't invent a booking id.
    _ => UnexpectedFailure('Malformed idempotency conflict: ${e.message}'),
  },
};
