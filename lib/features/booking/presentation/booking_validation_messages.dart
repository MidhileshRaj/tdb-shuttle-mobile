import 'package:tbd_shuttle_mobile/core/domain/validation_error.dart';
import 'package:tbd_shuttle_mobile/core/presentation/l10n/l10n.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/passenger_name.dart';

/// User-facing text for booking-form validation codes from the domain.
abstract final class BookingValidationMessages {
  static String? name(AppLocalizations l10n, ValidationError? error) =>
      switch (error) {
        null => null,
        ValidationError.required => l10n.nameRequired,
        ValidationError.tooShort => l10n.nameTooShort(PassengerName.minLength),
        ValidationError.tooLong => l10n.nameTooLong(PassengerName.maxLength),
        ValidationError.invalidCharacters => l10n.nameInvalidCharacters,
        _ => l10n.nameInvalid,
      };

  static String? phone(AppLocalizations l10n, ValidationError? error) =>
      switch (error) {
        null => null,
        ValidationError.required => l10n.phoneRequired,
        _ => l10n.phoneInvalid,
      };

  static String? seats(
    AppLocalizations l10n,
    ValidationError? error, {
    required int max,
  }) => switch (error) {
    null => null,
    ValidationError.aboveMaximum when max == 0 => l10n.seatsNoneLeft,
    ValidationError.aboveMaximum => l10n.seatsAtMost(max),
    _ => l10n.seatsAtLeastOne,
  };
}
