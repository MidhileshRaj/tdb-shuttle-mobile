import 'package:flutter_test/flutter_test.dart';
import 'package:tbd_shuttle_mobile/api/api_exception.dart';
import 'package:tbd_shuttle_mobile/core/data/api_call_guard.dart';
import 'package:tbd_shuttle_mobile/core/domain/failures.dart';
import 'package:tbd_shuttle_mobile/core/domain/ids.dart';

void main() {
  test('an idempotency conflict names the booking already placed', () {
    final failure = mapApiException(
      const ApiException(
        ApiErrorCode.idempotencyConflict,
        'Key reused',
        details: {'bookingId': 'TDB-100007', 'seats': 3},
      ),
    );

    expect(
      failure,
      isA<BookingAlreadyPlacedFailure>()
          .having((f) => f.bookingId, 'bookingId', BookingId('TDB-100007'))
          .having((f) => f.seats, 'seats', 3)
          .having((f) => f.outcomeUnknown, 'outcomeUnknown', isFalse),
    );
  });

  test('a conflict without details is not turned into a made-up booking', () {
    final failure = mapApiException(
      const ApiException(ApiErrorCode.idempotencyConflict, 'Key reused'),
    );
    expect(failure, isA<UnexpectedFailure>());
  });

  test('a lost response is a network failure with an unknown outcome', () {
    final failure = mapApiException(
      const ApiException(ApiErrorCode.network, 'lost'),
    );
    expect(failure, isA<NetworkFailure>());
    expect(failure.outcomeUnknown, isTrue);
  });
}
