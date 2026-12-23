// P1 acceptance criteria, end to end through the real app:
// - booking 3 seats on a trip with 10 remaining shows 7 remaining afterwards;
// - the form does not allow more seats than remain on the trip;
// - the form is validated before it is sent;
// - a failed booking keeps the form and can be retried.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tbd_shuttle_mobile/api/dtos.dart';
import 'package:tbd_shuttle_mobile/api/mock_shuttle_api.dart';
import 'package:tbd_shuttle_mobile/core/domain/ids.dart';
import 'package:tbd_shuttle_mobile/features/booking/presentation/screens/booking_screen.dart';

import '../../../helpers/test_app.dart';

const _phone = '9123456789';

Future<void> _openBookingForm(WidgetTester tester, TripId tripId) async {
  await tester.tap(find.byKey(SeedTrips.tomorrowChip));
  await tester.pumpAndSettle();
  await tester.tap(tripTile(tripId));
  await tester.pumpAndSettle();
  expect(find.text('Book seats'), findsOneWidget);
}

Future<void> _fillForm(WidgetTester tester, {int extraSeats = 0}) async {
  await tester.enterText(find.byKey(BookingFormKeys.name), 'Ravi Kumar');
  await tester.enterText(find.byKey(BookingFormKeys.phone), _phone);
  for (var i = 0; i < extraSeats; i++) {
    await tester.tap(find.byKey(BookingFormKeys.seatsIncrement));
    await tester.pump();
  }
}

String _seatsShown(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(BookingFormKeys.seatsValue)).data!;

bool _canIncrement(WidgetTester tester) =>
    tester
        .widget<IconButton>(find.byKey(BookingFormKeys.seatsIncrement))
        .onPressed !=
    null;

/// Talks to the mock server directly. `runAsync` lets its real timers run;
/// inside `testWidgets` time is otherwise fake and they would never fire.
Future<T> _server<T>(WidgetTester tester, Future<T> Function() call) async =>
    (await tester.runAsync(call)) as T;

/// Another sales channel (bus-stand counter) books seats on the server.
Future<void> _counterSale(
  WidgetTester tester,
  MockShuttleApi api,
  TripId tripId,
  int seats,
) => _server(
  tester,
  () => api.createBooking(
    BookingRequestDto(
      idempotencyKey: 'counter-sale-${tripId.value}-$seats',
      tripId: tripId.value,
      passengerName: 'Counter Sale',
      phone: '9000000000',
      seats: seats,
    ),
  ),
);

void main() {
  testWidgets('booking 3 seats on a trip with 10 remaining shows 7 remaining', (
    tester,
  ) async {
    final api = reliableApi();
    await pumpApp(tester, api);
    await tester.tap(find.byKey(SeedTrips.tomorrowChip));
    await tester.pumpAndSettle();
    expect(inTile(SeedTrips.tenLeft, '10 seats left'), findsOneWidget);

    await _openBookingForm(tester, SeedTrips.tenLeft);
    await _fillForm(tester, extraSeats: 2);
    expect(_seatsShown(tester), '3');

    await tester.tap(find.byKey(BookingFormKeys.submit));
    await tester.pumpAndSettle();

    // Back on the trip list, which now reflects the booking.
    expect(find.text('Book seats'), findsNothing);
    expect(inTile(SeedTrips.tenLeft, '7 seats left'), findsOneWidget);
    expect(find.textContaining('Booked 3 seats'), findsOneWidget);

    final bookings = await _server(tester, () => api.getBookings(_phone));
    expect(bookings, hasLength(1));
    expect(bookings.single.seats, 3);
  });

  testWidgets('the form does not allow more seats than remain', (tester) async {
    final api = reliableApi();
    await _counterSale(tester, api, SeedTrips.tenLeft, 3); // 7 left
    await pumpApp(tester, api);

    await _openBookingForm(tester, SeedTrips.tenLeft);
    for (var i = 0; i < 12; i++) {
      await tester.tap(find.byKey(BookingFormKeys.seatsIncrement));
      await tester.pump();
    }

    expect(_seatsShown(tester), '7');
    expect(_canIncrement(tester), isFalse);
    expect(find.text('Up to 7 on this bus'), findsOneWidget);
  });

  testWidgets('invalid input is rejected before anything is sent', (
    tester,
  ) async {
    final api = reliableApi();
    await pumpApp(tester, api);
    await _openBookingForm(tester, SeedTrips.tenLeft);

    await tester.tap(find.byKey(BookingFormKeys.submit));
    await tester.pumpAndSettle();
    expect(find.text("Enter the pilgrim's name"), findsOneWidget);
    expect(find.text('Enter a mobile number'), findsOneWidget);

    await tester.enterText(find.byKey(BookingFormKeys.name), 'Ravi Kumar');
    await tester.enterText(find.byKey(BookingFormKeys.phone), '12345');
    await tester.tap(find.byKey(BookingFormKeys.submit));
    await tester.pumpAndSettle();
    expect(
      find.text('Enter a valid 10-digit Indian mobile number'),
      findsOneWidget,
    );

    // Still on the form, and the server was never asked.
    expect(find.text('Book seats'), findsOneWidget);
    final trips = await _server(
      tester,
      () => api.getTrips('NLK-PMB', DateTime.utc(2026, 12, 24)),
    );
    expect(
      trips.firstWhere((t) => t.id == SeedTrips.tenLeft.value).remainingSeats,
      10,
    );
  });

  testWidgets('a failed booking keeps the form values and a retry succeeds', (
    tester,
  ) async {
    final api = reliableApi();
    await pumpApp(tester, api);
    await _openBookingForm(tester, SeedTrips.tenLeft);
    await _fillForm(tester, extraSeats: 1);

    api.failureRate = 1;
    await tester.tap(find.byKey(BookingFormKeys.submit));
    await tester.pumpAndSettle();

    expect(find.byKey(BookingFormKeys.error), findsOneWidget);
    expect(find.textContaining("Couldn't reach the server"), findsOneWidget);
    expect(find.text('Ravi Kumar'), findsOneWidget);
    expect(find.text(_phone), findsOneWidget);
    expect(_seatsShown(tester), '2');

    api.failureRate = 0;
    await tester.tap(find.byKey(BookingFormKeys.submit));
    await tester.pumpAndSettle();

    expect(find.text('Book seats'), findsNothing);
    expect(inTile(SeedTrips.tenLeft, '8 seats left'), findsOneWidget);
    expect(await _server(tester, () => api.getBookings(_phone)), hasLength(1));
  });

  testWidgets('seats sold at the counter meanwhile: the server rejects, the '
      'form shows the real numbers and keeps the values', (tester) async {
    final api = reliableApi();
    await pumpApp(tester, api);
    await _openBookingForm(tester, SeedTrips.tenLeft);
    await _fillForm(tester, extraSeats: 4); // 5 seats

    await _counterSale(tester, api, SeedTrips.tenLeft, 8); // only 2 left now
    await tester.tap(find.byKey(BookingFormKeys.submit));
    await tester.pumpAndSettle();

    expect(find.textContaining('Only 2 seats are left'), findsOneWidget);
    expect(find.text('2 of 49 seats left'), findsOneWidget);
    expect(find.text('Ravi Kumar'), findsOneWidget);
    expect(await _server(tester, () => api.getBookings(_phone)), isEmpty);
  });
}
