import 'package:flutter_test/flutter_test.dart';
import 'package:tbd_shuttle_mobile/core/domain/failures.dart';
import 'package:tbd_shuttle_mobile/core/domain/validation_error.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/passenger_name.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/phone_number.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/seat_count.dart';

void main() {
  group('PhoneNumber', () {
    test('accepts common Indian formats and normalises to 10 digits', () {
      for (final input in [
        '9876543210',
        '98765 43210',
        '+91 98765-43210',
        '919876543210',
        '09876543210',
      ]) {
        expect(PhoneNumber(input).value, '9876543210', reason: input);
      }
      expect(PhoneNumber('9876543210').formatted, '98765 43210');
    });

    test('rejects invalid numbers', () {
      expect(PhoneNumber.validate(''), ValidationError.required);
      expect(PhoneNumber.validate('12345'), ValidationError.invalidFormat);
      expect(PhoneNumber.validate('5876543210'), ValidationError.invalidFormat);
      expect(PhoneNumber.validate('98765abcde'), ValidationError.invalidFormat);
      expect(() => PhoneNumber('123'), throwsA(isA<ValidationFailure>()));
      expect(PhoneNumber.tryParse('123'), isNull);
    });
  });

  group('PassengerName', () {
    test('trims, collapses spaces and accepts Malayalam', () {
      expect(PassengerName('  Ravi   Kumar ').value, 'Ravi Kumar');
      expect(PassengerName.validate('രാമൻ നായർ'), isNull);
      expect(PassengerName.validate("D'Souza-Menon"), isNull);
    });

    test('rejects empty, short, long and symbolic names', () {
      expect(PassengerName.validate('   '), ValidationError.required);
      expect(PassengerName.validate('A'), ValidationError.tooShort);
      expect(PassengerName.validate('A' * 61), ValidationError.tooLong);
      expect(
        PassengerName.validate('Ravi123'),
        ValidationError.invalidCharacters,
      );
    });
  });

  group('SeatCount', () {
    test('enforces the per-booking cap and the seats available', () {
      expect(SeatCount.validate(null), ValidationError.required);
      expect(SeatCount.validate(0), ValidationError.belowMinimum);
      expect(SeatCount.validate(10), isNull);
      expect(SeatCount.validate(11), ValidationError.aboveMaximum);
      expect(SeatCount.validate(3, available: 10), isNull);
      expect(SeatCount.validate(4, available: 3), ValidationError.aboveMaximum);
      expect(SeatCount.validate(1, available: 0), ValidationError.aboveMaximum);
    });
  });
}
