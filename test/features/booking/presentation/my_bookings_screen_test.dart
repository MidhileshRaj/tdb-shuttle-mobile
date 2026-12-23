// My bookings, end to end against the seeded mock: look up by number,
// IST times, optimistic cancel with rollback, the departed reason.
//
// Seeded for the demo number at the test clock (23 Dec 2026, 12:00 IST):
// TDB-100001 Nilakkal → Pamba, 22 Dec 8:00 AM, 2 seats (departed);
// TDB-100002 Nilakkal → Pamba, 24 Dec 9:00 AM, 3 seats (confirmed);
// TDB-100003 Erumely → Pamba, 25 Dec 11:00 AM, 1 seat (cancelled).
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tbd_shuttle_mobile/api/mock_seed.dart';
import 'package:tbd_shuttle_mobile/api/mock_shuttle_api.dart';
import 'package:tbd_shuttle_mobile/app/app_dependencies.dart';
import 'package:tbd_shuttle_mobile/app/router.dart';
import 'package:tbd_shuttle_mobile/core/domain/ids.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/entities/saved_phone.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/phone_number.dart';
import 'package:tbd_shuttle_mobile/features/booking/presentation/screens/booking_screen.dart';
import 'package:tbd_shuttle_mobile/features/booking/presentation/screens/my_bookings_screen.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/bloc/trips_bloc.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/screens/trip_search_screen.dart';

import '../../../helpers/test_app.dart';

final _departed = BookingId('TDB-100001');
final _upcoming = BookingId('TDB-100002');
final _cancelled = BookingId('TDB-100003');
final _upcomingTrip = TripId('NLK-PMB-20261224-0900');

Finder _card(BookingId id) => find.byKey(MyBookingsScreen.bookingKey(id));

Finder _inCard(BookingId id, String text) =>
    find.descendant(of: _card(id), matching: find.text(text));

Future<void> _open(
  WidgetTester tester,
  MockShuttleApi api, {
  SavedPhone phone = SavedPhone.initial,
}) async {
  await pumpAppWith(
    tester,
    AppDependencies(api: api, clock: testClock, restoredPhone: phone),
  );
  await openTab(tester, AppTabs.myBookings.key);
}

Future<void> _lookUp(WidgetTester tester, String phone) async {
  await tester.enterText(find.byKey(MyBookingsScreen.phoneFieldKey), phone);
  await tester.tap(find.byKey(MyBookingsScreen.lookupKey));
  await tester.pumpAndSettle();
}

Future<void> _confirmCancel(WidgetTester tester, BookingId id) async {
  await tester.tap(find.byKey(MyBookingsScreen.cancelKey(id)));
  await tester.pumpAndSettle();
  expect(find.text('Cancel this booking?'), findsOneWidget);
  await tester.tap(find.byKey(MyBookingsScreen.confirmCancelKey));
}

void main() {
  testWidgets('lists bookings by number with route, IST date and time, '
      'seats and status', (tester) async {
    await _open(tester, reliableApi());
    expect(find.text('Find your bookings'), findsOneWidget);

    await _lookUp(tester, MockSeed.demoPhone);

    expect(find.text('Upcoming'), findsOneWidget);
    expect(find.text('Past'), findsOneWidget);
    expect(_inCard(_upcoming, 'Nilakkal → Pamba'), findsOneWidget);
    expect(
      _inCard(_upcoming, 'Thursday, 24 December · 9:00 AM IST'),
      findsOneWidget,
    );
    expect(_inCard(_upcoming, '3 seats · Ayyappa Das'), findsOneWidget);
    expect(_inCard(_upcoming, 'Confirmed'), findsOneWidget);
    expect(_inCard(_cancelled, 'Erumely → Pamba'), findsOneWidget);
    expect(_inCard(_cancelled, 'Cancelled'), findsOneWidget);
    expect(_inCard(_departed, 'Departed'), findsOneWidget);

    // Only the upcoming, confirmed booking offers to cancel.
    expect(find.byKey(MyBookingsScreen.cancelKey(_upcoming)), findsOneWidget);
    expect(find.byKey(MyBookingsScreen.cancelKey(_cancelled)), findsNothing);
    expect(find.byKey(MyBookingsScreen.cancelKey(_departed)), findsNothing);
  });

  testWidgets('a departed booking says why it cannot be cancelled', (
    tester,
  ) async {
    await _open(tester, reliableApi());
    await _lookUp(tester, MockSeed.demoPhone);

    final reason = find.byKey(MyBookingsScreen.blockerKey(_departed));
    expect(reason, findsOneWidget);
    expect(
      find.descendant(
        of: reason,
        matching: find.text(
          "Can't be cancelled: this bus left at 8:00 AM IST.",
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a number without bookings, and an invalid number', (
    tester,
  ) async {
    await _open(tester, reliableApi());

    await _lookUp(tester, '12345');
    expect(
      find.text('Enter a valid 10-digit Indian mobile number'),
      findsOneWidget,
    );

    await _lookUp(tester, '9123456789');
    expect(find.text('No bookings for 91234 56789'), findsOneWidget);
  });

  testWidgets('a remembered number shows its bookings straight away', (
    tester,
  ) async {
    await _open(
      tester,
      reliableApi(),
      phone: SavedPhone(phone: PhoneNumber(MockSeed.demoPhone)),
    );
    expect(_card(_upcoming), findsOneWidget);
    final field = tester.widget<EditableText>(
      find.descendant(
        of: find.byKey(MyBookingsScreen.phoneFieldKey),
        matching: find.byType(EditableText),
      ),
    );
    expect(field.controller.text, '98765 43210');
  });

  testWidgets('cancelling shows at once, then is confirmed, and the seats go '
      'back on the bus list', (tester) async {
    final api = MockShuttleApi(
      failureRate: 0,
      responseLossRate: 0,
      minLatency: const Duration(seconds: 1),
      maxLatency: const Duration(seconds: 1),
      clock: testClock,
    );
    await pumpAppWith(tester, AppDependencies(api: api, clock: testClock));
    // The bus list shows tomorrow, which has the booked bus.
    await tester.tap(find.byKey(SeedTrips.tomorrowChip));
    await tester.pumpAndSettle();
    int seatsLeft() => tester
        .element(find.byType(TripSearchScreen, skipOffstage: false))
        .read<TripsBloc>()
        .state
        .trips
        .firstWhere((t) => t.id == _upcomingTrip)
        .remainingSeats;
    final before = seatsLeft();

    await openTab(tester, AppTabs.myBookings.key);
    await _lookUp(tester, MockSeed.demoPhone);
    await _confirmCancel(tester, _upcoming);
    await tester.pump(const Duration(milliseconds: 300));

    // Optimistic: shown as cancelling before the server has answered.
    expect(_inCard(_upcoming, 'Cancelling'), findsOneWidget);
    expect(_inCard(_upcoming, 'Cancelling…'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    expect(_inCard(_upcoming, 'Cancelled'), findsOneWidget);
    expect(find.byKey(MyBookingsScreen.cancelKey(_upcoming)), findsNothing);
    expect(
      find.text('Booking TDB-100002 cancelled. 3 seats released.'),
      findsOneWidget,
    );

    // Let the quiet bus-list refresh finish.
    await tester.pump(const Duration(seconds: 2));
    expect(seatsLeft(), before + 3);
    await tester.pumpAndSettle();
  });

  testWidgets('"Keep booking" leaves it as it was', (tester) async {
    await _open(tester, reliableApi());
    await _lookUp(tester, MockSeed.demoPhone);

    await tester.tap(find.byKey(MyBookingsScreen.cancelKey(_upcoming)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(MyBookingsScreen.keepBookingKey));
    await tester.pumpAndSettle();

    expect(_inCard(_upcoming, 'Confirmed'), findsOneWidget);
  });

  testWidgets('a failed cancel is rolled back with an error, and Retry '
      'cancels it', (tester) async {
    final api = reliableApi();
    await _open(tester, api);
    await _lookUp(tester, MockSeed.demoPhone);

    api.failureRate = 1;
    await _confirmCancel(tester, _upcoming);
    await tester.pumpAndSettle();

    expect(_inCard(_upcoming, 'Confirmed'), findsOneWidget);
    expect(
      find.textContaining(
        "Couldn't confirm that booking TDB-100002 was "
        'cancelled.',
      ),
      findsOneWidget,
    );

    api.failureRate = 0;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(_inCard(_upcoming, 'Cancelled'), findsOneWidget);
  });

  testWidgets('when the answer to a cancel is lost, Retry finds it already '
      'cancelled and reports success, not an error', (tester) async {
    final api = reliableApi();
    await _open(tester, api);
    await _lookUp(tester, MockSeed.demoPhone);

    // The server cancels it, but the answer never arrives.
    api.responseLossRate = 1;
    await _confirmCancel(tester, _upcoming);
    await tester.pumpAndSettle();
    expect(_inCard(_upcoming, 'Confirmed'), findsOneWidget);

    api.responseLossRate = 0;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(_inCard(_upcoming, 'Cancelled'), findsOneWidget);
    expect(
      find.text('Booking TDB-100002 cancelled. 3 seats released.'),
      findsOneWidget,
    );
  });

  testWidgets('a booking made in the app appears in My bookings', (
    tester,
  ) async {
    await _open(tester, reliableApi());
    await _lookUp(tester, MockSeed.demoPhone);
    expect(find.byType(Card), findsNWidgets(3));

    await openTab(tester, AppTabs.find.key);
    await tester.tap(find.byKey(SeedTrips.tomorrowChip));
    await tester.pumpAndSettle();
    await tester.tap(tripTile(SeedTrips.tenLeft));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(BookingFormKeys.name), 'Ayyappa Das');
    await tester.enterText(
      find.byKey(BookingFormKeys.phone),
      MockSeed.demoPhone,
    );
    await tester.tap(find.byKey(BookingFormKeys.submit));
    await tester.pumpAndSettle();

    await openTab(tester, AppTabs.myBookings.key);
    final made = BookingId('TDB-100004');
    expect(
      _inCard(made, 'Thursday, 24 December · 8:00 PM IST'),
      findsOneWidget,
    );
    expect(_inCard(made, 'Confirmed'), findsOneWidget);
  });
}
