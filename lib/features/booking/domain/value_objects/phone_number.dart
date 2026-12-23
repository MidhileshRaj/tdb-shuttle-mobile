import 'package:tbd_shuttle_mobile/core/domain/failures.dart';
import 'package:tbd_shuttle_mobile/core/domain/validation_error.dart';

/// An Indian mobile number, stored as its 10 national digits.
///
/// Accepts common ways people type it: spaces, dashes, brackets, and a
/// `+91`, `91` or `0` prefix. Mobile numbers start with 6–9.
final class PhoneNumber {
  const PhoneNumber._(this.value);

  factory PhoneNumber(String raw) {
    final error = validate(raw);
    if (error != null) {
      throw ValidationFailure(
        'Invalid phone number (${error.name})',
        field: 'phone',
      );
    }
    return PhoneNumber._(_nationalDigits(raw));
  }

  static final RegExp _separators = RegExp(r'[\s\-().]');
  static final RegExp _mobile = RegExp(r'^[6-9]\d{9}$');

  static ValidationError? validate(String raw) {
    final compact = raw.replaceAll(_separators, '');
    if (compact.isEmpty) return ValidationError.required;
    if (!_mobile.hasMatch(_nationalDigits(raw))) {
      return ValidationError.invalidFormat;
    }
    return null;
  }

  static PhoneNumber? tryParse(String raw) =>
      validate(raw) == null ? PhoneNumber._(_nationalDigits(raw)) : null;

  static String _nationalDigits(String raw) {
    var digits = raw.replaceAll(_separators, '');
    if (digits.startsWith('+91')) {
      digits = digits.substring(3);
    } else if (digits.length == 12 && digits.startsWith('91')) {
      digits = digits.substring(2);
    } else if (digits.length == 11 && digits.startsWith('0')) {
      digits = digits.substring(1);
    }
    return digits;
  }

  /// 10 digits, e.g. `9876543210`.
  final String value;

  /// Human-friendly grouping, e.g. `98765 43210`.
  String get formatted => '${value.substring(0, 5)} ${value.substring(5)}';

  @override
  bool operator ==(Object other) =>
      other is PhoneNumber && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => value;
}
