import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tbd_shuttle_mobile/api/mock_shuttle_api.dart';
import 'package:tbd_shuttle_mobile/core/domain/failures.dart';
import 'package:tbd_shuttle_mobile/features/booking/booking_dependencies.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/entities/booking_request.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/passenger_name.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/phone_number.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/seat_count.dart';
import 'package:tbd_shuttle_mobile/features/booking/presentation/bloc/booking_submit_bloc.dart';

import '../../../helpers/test_app.dart';

void main() {
  late MockShuttleApi api;

  final request = BookingRequest(
    tripId: SeedTrips.tenLeft,
    passengerName: PassengerName('Ravi Kumar'),
    phone: PhoneNumber('9123456789'),
    seats: SeatCount(3),
  );

  setUp(() => api = reliableApi());

  BookingSubmitBloc build() =>
      BookingSubmitBloc(BookingModule(api, testClock).createBooking);

  blocTest<BookingSubmitBloc, BookingSubmitState>(
    'emits submitting, then the confirmed booking',
    build: build,
    act: (bloc) => bloc.add(BookingSubmitted(request)),
    expect: () => [
      const BookingSubmitState(status: BookingSubmitStatus.submitting),
      isA<BookingSubmitState>()
          .having((s) => s.status, 'status', BookingSubmitStatus.success)
          .having((s) => s.booking?.seats, 'seats', 3),
    ],
  );

  blocTest<BookingSubmitBloc, BookingSubmitState>(
    'emits a failure the user can retry from',
    build: () {
      api.failureRate = 1;
      return build();
    },
    act: (bloc) => bloc.add(BookingSubmitted(request)),
    expect: () => [
      const BookingSubmitState(status: BookingSubmitStatus.submitting),
      isA<BookingSubmitState>()
          .having((s) => s.status, 'status', BookingSubmitStatus.failure)
          .having((s) => s.error, 'error', isA<NetworkFailure>()),
    ],
  );

  blocTest<BookingSubmitBloc, BookingSubmitState>(
    'ignores a second submit while the first is in flight',
    build: () => BookingSubmitBloc(
      BookingModule(
        MockShuttleApi(
          failureRate: 0,
          responseLossRate: 0,
          minLatency: const Duration(milliseconds: 50),
          maxLatency: const Duration(milliseconds: 50),
          clock: testClock,
        ),
        testClock,
      ).createBooking,
    ),
    act: (bloc) => bloc
      ..add(BookingSubmitted(request))
      ..add(BookingSubmitted(request)),
    wait: const Duration(milliseconds: 200),
    expect: () => [
      const BookingSubmitState(status: BookingSubmitStatus.submitting),
      isA<BookingSubmitState>().having(
        (s) => s.status,
        'status',
        BookingSubmitStatus.success,
      ),
    ],
  );
}
