/// Error codes the (mock) backend can return, mirroring what an HTTP API
/// would put in an error body.
enum ApiErrorCode {
  /// Transport failure: the response never arrived.
  network,
  notFound,
  badRequest,
  tripDeparted,
  insufficientSeats,
  alreadyCancelled,

  /// The idempotency key was already used for a different request (HTTP 409
  /// / 422 in real APIs). `details` names the booking it created.
  idempotencyConflict,
}

class ApiException implements Exception {
  const ApiException(this.code, this.message, {this.details = const {}});

  final ApiErrorCode code;
  final String message;

  /// Structured extras, e.g. `{'remainingSeats': 4}`.
  final Map<String, Object> details;

  @override
  String toString() => 'ApiException(${code.name}): $message';
}
