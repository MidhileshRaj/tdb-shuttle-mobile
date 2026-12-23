import 'package:tbd_shuttle_mobile/core/domain/failures.dart';
import 'package:tbd_shuttle_mobile/core/domain/validation_error.dart';

/// A pilgrim's name as printed on the booking.
///
/// Accepts letters from any script (Malayalam included, with its combining
/// marks and ZWJ/ZWNJ), spaces, dots, apostrophes and hyphens.
final class PassengerName {
  const PassengerName._(this.value);

  factory PassengerName(String raw) {
    final error = validate(raw);
    if (error != null) {
      throw ValidationFailure(
        'Invalid passenger name (${error.name})',
        field: 'name',
      );
    }
    return PassengerName._(_normalise(raw));
  }

  static const int minLength = 2;
  static const int maxLength = 60;
  static final RegExp _allowed = RegExp(
    r"^[\p{L}\p{M}\u200C\u200D .'\-]+$",
    unicode: true,
  );
  static final RegExp _whitespace = RegExp(r'\s+');

  /// Null when [raw] is acceptable; otherwise why it is not.
  static ValidationError? validate(String raw) {
    final value = _normalise(raw);
    if (value.isEmpty) return ValidationError.required;
    if (value.length < minLength) return ValidationError.tooShort;
    if (value.length > maxLength) return ValidationError.tooLong;
    if (!_allowed.hasMatch(value)) return ValidationError.invalidCharacters;
    return null;
  }

  static String _normalise(String raw) =>
      raw.trim().replaceAll(_whitespace, ' ');

  final String value;

  @override
  bool operator ==(Object other) =>
      other is PassengerName && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => value;
}
