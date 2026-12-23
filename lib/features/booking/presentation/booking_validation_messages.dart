import 'package:tbd_shuttle_mobile/core/domain/validation_error.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/passenger_name.dart';

/// User-facing text for booking-form validation codes from the domain.
abstract final class BookingValidationMessages {
  static String? name(ValidationError? error) => switch (error) {
    null => null,
    ValidationError.required => "Enter the pilgrim's name",
    ValidationError.tooShort =>
      'Name must be at least ${PassengerName.minLength} characters',
    ValidationError.tooLong =>
      'Name must be at most ${PassengerName.maxLength} characters',
    ValidationError.invalidCharacters =>
      'Use letters, spaces, dots, hyphens or apostrophes only',
    _ => 'Enter a valid name',
  };

  static String? phone(ValidationError? error) => switch (error) {
    null => null,
    ValidationError.required => 'Enter a mobile number',
    _ => 'Enter a valid 10-digit Indian mobile number',
  };

  static String? seats(ValidationError? error, {required int max}) =>
      switch (error) {
        null => null,
        ValidationError.aboveMaximum when max == 0 =>
          'No seats are left on this bus',
        ValidationError.aboveMaximum =>
          'You can book at most $max ${max == 1 ? 'seat' : 'seats'}',
        _ => 'Choose at least 1 seat',
      };
}
