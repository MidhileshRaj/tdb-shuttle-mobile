// A screen reader walkthrough of the booking flow, in English and Malayalam,
// checked through the semantics tree that TalkBack and VoiceOver read:
// - each bus is one control, read as its time and seats, and a full bus
//   says it can't be booked;
// - a form sent with mistakes takes focus to the first field to fix;
// - the seat count is read out as it changes;
// - after booking, focus is back on the bus that was booked and the result
//   is in a live region, so it is read out;
// - a failed booking is read out, and the form keeps its values;
// - My bookings reads out how many bookings were found, and buttons say
//   which booking or number they act on.
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tbd_shuttle_mobile/api/mock_seed.dart';
import 'package:tbd_shuttle_mobile/api/mock_shuttle_api.dart';
import 'package:tbd_shuttle_mobile/app/router.dart';
import 'package:tbd_shuttle_mobile/core/presentation/formatters.dart';
import 'package:tbd_shuttle_mobile/features/booking/presentation/screens/booking_screen.dart';
import 'package:tbd_shuttle_mobile/features/booking/presentation/screens/my_bookings_screen.dart';

import '../helpers/test_app.dart';

const _phone = '9123456789';

/// Tomorrow 20:00 IST, when the bus with 10 seats left departs.
final _tenLeftDeparture = DateTime.utc(2026, 12, 24, 14, 30);

/// Tomorrow 21:00 IST, when the full bus departs.
final _fullDeparture = DateTime.utc(2026, 12, 24, 15, 30);

bool _hasFocus(WidgetTester tester, Key field) => tester
    .widget<EditableText>(
      find.descendant(
        of: find.byKey(field),
        matching: find.byType(EditableText),
      ),
    )
    .focusNode
    .hasFocus;

/// Whether [node] or anything inside it reads [text].
bool _reads(SemanticsNode node, String text) {
  if (node.label.contains(text)) return true;
  var found = false;
  node.visitChildren((child) {
    found = found || _reads(child, text);
    return !found;
  });
  return found;
}

/// A live region (read out when it appears or changes) that reads [text].
SemanticsFinder _liveRegionReading(String text) => find.semantics.byPredicate(
  (node) => node.flagsCollection.isLiveRegion && _reads(node, text),
  describeMatch: (_) => 'live region reading "$text"',
);

Future<void> _openTenLeft(WidgetTester tester) async {
  await tester.tap(find.byKey(SeedTrips.tomorrowChip));
  await tester.pumpAndSettle();
  await tester.tap(tripTile(SeedTrips.tenLeft));
  await tester.pumpAndSettle();
  expect(find.byType(BookingScreen), findsOneWidget);
}

void main() {
  for (final (locale, l10n) in [
    (const Locale('en'), en),
    (const Locale('ml'), ml),
  ]) {
    group('in ${locale.languageCode}', () {
      late AppFormat format;

      setUp(() {
        final binding = TestWidgetsFlutterBinding.instance;
        binding.platformDispatcher.localesTestValue = [locale];
        addTearDown(binding.platformDispatcher.clearLocalesTestValue);
      });

      Future<void> start(WidgetTester tester, MockShuttleApi api) async {
        await pumpApp(tester, api);
        // The app has loaded this language's date symbols by now.
        format = AppFormat(l10n);
      }

      testWidgets('each bus is read as one control with its time and seats', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        await start(tester, reliableApi());
        await tester.tap(find.byKey(SeedTrips.tomorrowChip));
        await tester.pumpAndSettle();

        expect(
          tester.getSemantics(tripTile(SeedTrips.tenLeft)),
          containsSemantics(
            label: l10n.tripTileBookable(
              format.time(_tenLeftDeparture),
              l10n.tripSeatsLeft(10),
            ),
            isButton: true,
            hasEnabledState: true,
            isEnabled: true,
            hasTapAction: true,
            isFocusable: true,
          ),
        );
        expect(
          tester.getSemantics(tripTile(SeedTrips.full)),
          containsSemantics(
            label: l10n.tripTileUnavailable(
              format.time(_fullDeparture),
              l10n.tripFull,
            ),
            isButton: false,
            hasEnabledState: true,
            isEnabled: false,
            hasTapAction: false,
          ),
        );
        semantics.dispose();
      });

      testWidgets('booking, from the bus list and back to it', (tester) async {
        final semantics = tester.ensureSemantics();
        final api = reliableApi();
        await start(tester, api);
        await _openTenLeft(tester);

        // Sent empty: focus goes to the first field to fix.
        await tester.tap(find.byKey(BookingFormKeys.submit));
        await tester.pumpAndSettle();
        expect(_hasFocus(tester, BookingFormKeys.name), isTrue);
        expect(find.byType(BookingScreen), findsOneWidget);

        // Name fixed, number still missing: focus goes to the number.
        await tester.enterText(find.byKey(BookingFormKeys.name), 'Ravi Kumar');
        await tester.tap(find.byKey(BookingFormKeys.submit));
        await tester.pumpAndSettle();
        expect(_hasFocus(tester, BookingFormKeys.phone), isTrue);
        await tester.enterText(find.byKey(BookingFormKeys.phone), _phone);

        // The seat count is read out as it changes.
        await tester.tap(find.byKey(BookingFormKeys.seatsIncrement));
        await tester.pump();
        expect(
          find.semantics.byLabel(l10n.seatsSelected(l10n.seats(2))),
          findsOne,
        );
        expect(
          tester.getSemantics(find.byKey(BookingFormKeys.seatsValue)),
          containsSemantics(
            label: l10n.seatsSelected(l10n.seats(2)),
            isLiveRegion: true,
          ),
        );

        await tester.tap(find.byKey(BookingFormKeys.submit));
        await tester.pumpAndSettle();

        // Back on the bus list, with focus on the bus just booked.
        expect(find.byType(BookingScreen), findsNothing);
        expect(
          tester.getSemantics(tripTile(SeedTrips.tenLeft)),
          containsSemantics(
            label: l10n.tripTileBookable(
              format.time(_tenLeftDeparture),
              l10n.tripSeatsLeft(8),
            ),
            isFocused: true,
          ),
        );

        // The result is in a live region, so it is read out.
        final bookings = await tester.runAsync(() => api.getBookings(_phone));
        final message = l10n.bookedMessage(
          l10n.seats(2),
          format.time(_tenLeftDeparture),
          bookings!.single.id,
        );
        expect(
          find.descendant(
            of: find.byType(SnackBar),
            matching: find.text(message),
          ),
          findsOneWidget,
        );
        expect(_liveRegionReading(message), findsOne);

        // The number used is now saved; its Forget button says what it
        // forgets.
        await openTab(tester, AppTabs.settings.key);
        expect(find.semantics.byLabel(l10n.forgetSemantics), findsOne);
        semantics.dispose();
      });

      testWidgets('a failed booking is read out and keeps the form', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        final api = MockShuttleApi(
          clock: testClock,
          minLatency: Duration.zero,
          maxLatency: Duration.zero,
          failureRate: 0,
          responseLossRate: 0,
        );
        await start(tester, api);
        await _openTenLeft(tester);
        await tester.enterText(find.byKey(BookingFormKeys.name), 'Ravi Kumar');
        await tester.enterText(find.byKey(BookingFormKeys.phone), _phone);

        api.failureRate = 1;
        await tester.tap(find.byKey(BookingFormKeys.submit));
        await tester.pumpAndSettle();

        expect(find.byType(BookingScreen), findsOneWidget);
        expect(
          tester.getSemantics(find.byKey(BookingFormKeys.error)),
          containsSemantics(isLiveRegion: true),
        );
        expect(find.text('Ravi Kumar'), findsOneWidget);
        semantics.dispose();
      });

      testWidgets('My bookings reads out what the lookup found', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        final api = reliableApi();
        await start(tester, api);
        await openTab(tester, AppTabs.myBookings.key);
        expect(find.semantics.byLabel(l10n.showBookingsSemantics), findsOne);

        await tester.enterText(
          find.byKey(MyBookingsScreen.phoneFieldKey),
          MockSeed.demoPhone,
        );
        await tester.tap(find.byKey(MyBookingsScreen.lookupKey));
        await tester.pumpAndSettle();

        final bookings = await tester.runAsync(
          () => api.getBookings(MockSeed.demoPhone),
        );
        expect(
          tester.getSemantics(find.byKey(MyBookingsScreen.summaryKey)),
          containsSemantics(
            label: l10n.bookingsFound(bookings!.length),
            isLiveRegion: true,
          ),
        );
        expect(
          find.semantics.byLabel(l10n.cancelBookingSemantics('TDB-100002')),
          findsOne,
        );
        semantics.dispose();
      });
    });
  }
}
