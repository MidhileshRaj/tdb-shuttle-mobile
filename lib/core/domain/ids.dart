/// Typed identifiers shared across bounded contexts.
///
/// Wrapping raw strings prevents passing a trip id where a route id is
/// expected, and validates ids that arrive from outside (deep links).
library;

/// Route code such as `NLK-PMB` (origin code, dash, destination code).
final class RouteId {
  const RouteId._(this.value);

  factory RouteId(String raw) {
    final id = tryParse(raw);
    if (id == null) throw ArgumentError.value(raw, 'raw', 'Invalid route id');
    return id;
  }

  static final RegExp _pattern = RegExp(r'^[A-Z]{2,5}-[A-Z]{2,5}$');

  /// Case-insensitive; returns null when [raw] is not a valid route code.
  static RouteId? tryParse(String? raw) {
    final normalised = raw?.trim().toUpperCase() ?? '';
    return _pattern.hasMatch(normalised) ? RouteId._(normalised) : null;
  }

  final String value;

  @override
  bool operator ==(Object other) => other is RouteId && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => value;
}

final class TripId {
  TripId(String raw) : value = raw.trim() {
    if (value.isEmpty) throw ArgumentError.value(raw, 'raw', 'Empty trip id');
  }

  final String value;

  @override
  bool operator ==(Object other) => other is TripId && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => value;
}

final class BookingId {
  BookingId(String raw) : value = raw.trim() {
    if (value.isEmpty) {
      throw ArgumentError.value(raw, 'raw', 'Empty booking id');
    }
  }

  final String value;

  @override
  bool operator ==(Object other) => other is BookingId && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => value;
}
