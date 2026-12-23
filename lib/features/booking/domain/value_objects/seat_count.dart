import 'package:tbd_shuttle_mobile/core/domain/failures.dart';
import 'package:tbd_shuttle_mobile/core/domain/validation_error.dart';

/// Number of seats in one booking.
final class SeatCount {
  const SeatCount._(this.value);

  factory SeatCount(int value) {
    final error = validate(value);
    if (error != null) {
      throw ValidationFailure(
        'Invalid seat count (${error.name})',
        field: 'seats',
      );
    }
    return SeatCount._(value);
  }

  static const int min = 1;

  /// Business cap per booking, so one person can't take a whole bus.
  static const int maxPerBooking = 10;

  /// Validates against the per-booking cap and, when given, the seats
  /// actually [available] on the chosen trip.
  static ValidationError? validate(int? value, {int? available}) {
    if (value == null) return ValidationError.required;
    if (value < min) return ValidationError.belowMinimum;
    final cap = available == null || available > maxPerBooking
        ? maxPerBooking
        : available;
    if (value > cap) return ValidationError.aboveMaximum;
    return null;
  }

  final int value;

  @override
  bool operator ==(Object other) => other is SeatCount && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => '$value';
}
