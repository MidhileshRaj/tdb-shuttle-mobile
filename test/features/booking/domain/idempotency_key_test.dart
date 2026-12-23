import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tbd_shuttle_mobile/core/domain/failures.dart';
import 'package:tbd_shuttle_mobile/core/domain/ids.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/idempotency_key.dart';

void main() {
  group('IdempotencyKey', () {
    test('generates a version 4 UUID', () {
      final key = IdempotencyKey.generate();
      expect(
        key.value,
        matches(
          RegExp(
            r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-'
            r'[0-9a-f]{12}$',
          ),
        ),
      );
    });

    test('every generated key is different', () {
      final keys = {for (var i = 0; i < 1000; i++) IdempotencyKey.generate()};
      expect(keys, hasLength(1000));
    });

    test('a seeded generator is repeatable, for tests', () {
      expect(
        IdempotencyKey.generate(Random(7)),
        IdempotencyKey.generate(Random(7)),
      );
    });

    test('rejects keys the server would refuse', () {
      expect(() => IdempotencyKey('short'), throwsArgumentError);
      expect(() => IdempotencyKey('has spaces in it'), throwsArgumentError);
      expect(() => IdempotencyKey('x' * 65), throwsArgumentError);
      expect(IdempotencyKey('attempt-0001').value, 'attempt-0001');
    });
  });

  group('Failure.outcomeUnknown', () {
    test('is true only when no readable answer arrived', () {
      expect(const NetworkFailure().outcomeUnknown, isTrue);
      expect(const UnexpectedFailure('bad json').outcomeUnknown, isTrue);
      for (final answered in <Failure>[
        const NotFoundFailure(),
        const ValidationFailure('bad'),
        const TripDepartedFailure(),
        const InsufficientSeatsFailure(remainingSeats: 2),
        const BookingAlreadyCancelledFailure(),
        BookingAlreadyPlacedFailure(bookingId: BookingId('TDB-1'), seats: 2),
      ]) {
        expect(answered.outcomeUnknown, isFalse, reason: '$answered');
      }
    });
  });
}
