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
