// P3 end to end through the real app: a booking is never made twice, by a
// double tap, a slow request, or a retry after the response was lost.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tbd_shuttle_mobile/api/mock_shuttle_api.dart';
import 'package:tbd_shuttle_mobile/core/domain/ids.dart';
import 'package:tbd_shuttle_mobile/features/booking/presentation/screens/booking_screen.dart';

import '../../../helpers/test_app.dart';

const _phone = '9123456789';

/// A server that always answers, after [latency].
MockShuttleApi _slowApi(Duration latency) => MockShuttleApi(
  failureRate: 0,
  responseLossRate: 0,
  minLatency: latency,
  maxLatency: latency,
  clock: testClock,
);

Future<void> _openBookingForm(WidgetTester tester, TripId tripId) async {
  await tester.ensureVisible(find.byKey(SeedTrips.tomorrowChip));
  await tester.tap(find.byKey(SeedTrips.tomorrowChip));
  await tester.pumpAndSettle();
  await tester.tap(tripTile(tripId));
  await tester.pumpAndSettle();
  expect(find.text('Book seats'), findsOneWidget);
}

Future<void> _fillForm(WidgetTester tester, {required int seats}) async {
  await tester.enterText(find.byKey(BookingFormKeys.name), 'Ravi Kumar');
  await tester.enterText(find.byKey(BookingFormKeys.phone), _phone);
  for (var i = 1; i < seats; i++) {
    await tester.tap(find.byKey(BookingFormKeys.seatsIncrement));
    await tester.pump();
  }
}

/// The pilgrim's bookings as the server holds them. `runAsync` lets the
/// mock's real timers run; widget-test time is otherwise fake.
Future<int> _bookingsOnServer(WidgetTester tester, MockShuttleApi api) async {
  final (failureRate, lossRate) = (api.failureRate, api.responseLossRate);
  api
    ..failureRate = 0
    ..responseLossRate = 0;
  final bookings = await tester.runAsync(() => api.getBookings(_phone));
  api
    ..failureRate = failureRate
    ..responseLossRate = lossRate;
  return bookings!.length;
}

Finder _errorWith(String text) => find.descendant(
  of: find.byKey(BookingFormKeys.error),
  matching: find.textContaining(text),
);

void main() {
  testWidgets('a double tap on Book creates one booking', (tester) async {
    final api = _slowApi(const Duration(milliseconds: 400));
    await pumpApp(tester, api);
    await _openBookingForm(tester, SeedTrips.tenLeft);
    await _fillForm(tester, seats: 3);

    // Both taps land before the button can redraw as disabled.
    await tester.tap(find.byKey(BookingFormKeys.submit));
    await tester.tap(find.byKey(BookingFormKeys.submit));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1)); // quiet list refresh

    expect(find.text('Book seats'), findsNothing);
    expect(inTile(SeedTrips.tenLeft, '7 seats left'), findsOneWidget);
    expect(await _bookingsOnServer(tester, api), 1);
  });

  testWidgets('while a slow booking is in flight the form is locked and back '
      'waits for the answer', (tester) async {
    final api = _slowApi(const Duration(seconds: 3));
    await pumpApp(tester, api);
    await _openBookingForm(tester, SeedTrips.tenLeft);
    await _fillForm(tester, seats: 2);

    await tester.tap(find.byKey(BookingFormKeys.submit));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Booking…'), findsOneWidget);
    final button = tester.widget<FilledButton>(
      find.byKey(BookingFormKeys.submit),
    );
    expect(button.onPressed, isNull);

    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.text('Book seats'), findsOneWidget, reason: 'still on form');
    expect(find.text(BookingScreen.waitMessage), findsOneWidget);

    await tester.pumpAndSettle();
    // The list refreshes quietly after a booking; let that slow call finish.
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('Book seats'), findsNothing);
    expect(inTile(SeedTrips.tenLeft, '8 seats left'), findsOneWidget);
    expect(await _bookingsOnServer(tester, api), 1);
  });

  testWidgets('the response is lost after the server booked: the retry '
      'returns that booking instead of a second one', (tester) async {
    final api = reliableApi();
    await pumpApp(tester, api);
    await _openBookingForm(tester, SeedTrips.tenLeft);
    await _fillForm(tester, seats: 3);

    api.responseLossRate = 1;
    await tester.tap(find.byKey(BookingFormKeys.submit));
    await tester.pumpAndSettle();

    expect(_errorWith("won't book you twice"), findsOneWidget);
    expect(find.text('Ravi Kumar'), findsOneWidget);
    expect(await _bookingsOnServer(tester, api), 1, reason: 'it did book');

    api.responseLossRate = 0;
    await tester.tap(find.byKey(BookingFormKeys.submit));
    await tester.pumpAndSettle();

    expect(find.text('Book seats'), findsNothing);
    expect(find.textContaining('Booked 3 seats'), findsOneWidget);
    expect(inTile(SeedTrips.tenLeft, '7 seats left'), findsOneWidget);
    expect(await _bookingsOnServer(tester, api), 1);
  });

  testWidgets('the request is lost before reaching the server: the retry '
      'books it once', (tester) async {
    final api = reliableApi();
    await pumpApp(tester, api);
    await _openBookingForm(tester, SeedTrips.tenLeft);
    await _fillForm(tester, seats: 3);

    api.failureRate = 1;
    await tester.tap(find.byKey(BookingFormKeys.submit));
    await tester.pumpAndSettle();
    expect(_errorWith("won't book you twice"), findsOneWidget);
    expect(await _bookingsOnServer(tester, api), 0);

    api.failureRate = 0;
    await tester.tap(find.byKey(BookingFormKeys.submit));
    await tester.pumpAndSettle();

    expect(inTile(SeedTrips.tenLeft, '7 seats left'), findsOneWidget);
    expect(await _bookingsOnServer(tester, api), 1);
  });

  testWidgets('changing the seats after a lost response reports the booking '
      'already made instead of booking again', (tester) async {
    final api = reliableApi();
    await pumpApp(tester, api);
    await _openBookingForm(tester, SeedTrips.tenLeft);
    await _fillForm(tester, seats: 3);

    api.responseLossRate = 1;
    await tester.tap(find.byKey(BookingFormKeys.submit));
    await tester.pumpAndSettle();
    api.responseLossRate = 0;

    await tester.tap(find.byKey(BookingFormKeys.seatsDecrement));
    await tester.pump();
    await tester.tap(find.byKey(BookingFormKeys.submit));
    await tester.pumpAndSettle();

    expect(_errorWith('had already gone through'), findsOneWidget);
    expect(_errorWith('3 seats'), findsOneWidget);
    expect(
      find.text('7 of 49 seats left'),
      findsOneWidget,
      reason: 'refreshed',
    );
    expect(await _bookingsOnServer(tester, api), 1);
  });

  testWidgets('leaving and reopening the form after a lost response still '
      'does not book twice', (tester) async {
    final api = reliableApi();
    await pumpApp(tester, api);
    await _openBookingForm(tester, SeedTrips.tenLeft);
    await _fillForm(tester, seats: 3);

    api.responseLossRate = 1;
    await tester.tap(find.byKey(BookingFormKeys.submit));
    await tester.pumpAndSettle();
    api.responseLossRate = 0;

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(tripTile(SeedTrips.tenLeft));
    await tester.pumpAndSettle();
    await _fillForm(tester, seats: 3);
    await tester.tap(find.byKey(BookingFormKeys.submit));
    await tester.pumpAndSettle();

    expect(inTile(SeedTrips.tenLeft, '7 seats left'), findsOneWidget);
    expect(await _bookingsOnServer(tester, api), 1);
  });
}
