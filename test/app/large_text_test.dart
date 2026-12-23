// The largest font size a phone offers (200% on Android 14+, and about the
// same in iOS's larger accessibility sizes) on a small phone screen, in
// English and Malayalam: every screen lays out with nothing overflowing.
// An overflow is reported as a rendering error, which fails the test.
//
// Tests draw every glyph as a 1 em box, wider than real fonts, so this errs
// on the safe side. Text cut short with an ellipsis can't be judged with
// that font; it was checked on an emulator at 200% in both languages.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tbd_shuttle_mobile/api/mock_seed.dart';
import 'package:tbd_shuttle_mobile/api/mock_shuttle_api.dart';
import 'package:tbd_shuttle_mobile/app/app.dart';
import 'package:tbd_shuttle_mobile/app/app_dependencies.dart';
import 'package:tbd_shuttle_mobile/app/router.dart';
import 'package:tbd_shuttle_mobile/core/domain/ids.dart';
import 'package:tbd_shuttle_mobile/core/presentation/l10n/l10n.dart';
import 'package:tbd_shuttle_mobile/features/booking/presentation/screens/booking_screen.dart';
import 'package:tbd_shuttle_mobile/features/booking/presentation/screens/my_bookings_screen.dart';
import 'package:tbd_shuttle_mobile/features/settings/domain/entities/theme_preference.dart';
import 'package:tbd_shuttle_mobile/features/settings/presentation/screens/settings_screen.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/screens/trip_search_screen.dart';

import '../helpers/test_app.dart';

/// A small phone: 360 × 760 dp, at 3 pixels per dp.
const _phoneSize = Size(1080, 2280);
const _largestText = 2.0;

Future<MockShuttleApi> _pumpLargeText(WidgetTester tester) async {
  tester.view.physicalSize = _phoneSize;
  tester.view.devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = _largestText;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final api = reliableApi();
  await tester.pumpWidget(
    TdbShuttleApp(
      dependencies: AppDependencies(api: api, clock: testClock),
    ),
  );
  await tester.pumpAndSettle();
  return api;
}

/// Scrolls the screen's main list from top to bottom, so every part of it
/// is built and laid out, then back to the top.
Future<void> _scrollThrough(WidgetTester tester) async {
  final list = find.byWidgetPredicate(
    (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
  );
  if (list.evaluate().isEmpty) return;
  for (var i = 0; i < 40; i++) {
    final position = tester.state<ScrollableState>(list.first).position;
    if (position.pixels >= position.maxScrollExtent) break;
    await tester.drag(list.first, const Offset(0, -400));
    await tester.pumpAndSettle();
  }
  tester.state<ScrollableState>(list.first).position.jumpTo(0);
  await tester.pumpAndSettle();
}

/// The screen's main (vertical) list.
Finder get _mainList => find
    .byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    )
    .first;

/// Scrolls [target] into view (it may not be built yet) and taps it.
Future<void> _scrollToAndTap(WidgetTester tester, Finder target) async {
  await tester.scrollUntilVisible(target, 300, scrollable: _mainList);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _openBooking(WidgetTester tester, TripId trip) async {
  await _scrollToAndTap(tester, find.byKey(SeedTrips.tomorrowChip));
  await _scrollToAndTap(tester, tripTile(trip));
  expect(find.byType(BookingScreen), findsOneWidget);
}

AppLocalizations _l10n(WidgetTester tester) =>
    AppLocalizations.of(tester.element(find.byType(BookingScreen)));

void main() {
  for (final locale in const [Locale('en'), Locale('ml')]) {
    group('in ${locale.languageCode} at the largest text size', () {
      setUp(() {
        final binding = TestWidgetsFlutterBinding.instance;
        binding.platformDispatcher.localesTestValue = [locale];
        addTearDown(binding.platformDispatcher.clearLocalesTestValue);
      });

      testWidgets('Find a bus, before and after picking a day', (tester) async {
        await _pumpLargeText(tester);
        await _scrollThrough(tester);
        await _scrollToAndTap(tester, find.byKey(SeedTrips.tomorrowChip));
        await _scrollThrough(tester);
      });

      testWidgets('the booking form, with its errors', (tester) async {
        await _pumpLargeText(tester);
        await _openBooking(tester, SeedTrips.tenLeft);
        await tester.ensureVisible(find.byKey(BookingFormKeys.submit));
        await tester.tap(find.byKey(BookingFormKeys.submit));
        await tester.pumpAndSettle();
        await _scrollThrough(tester);
      });

      testWidgets('the booking form for a full bus', (tester) async {
        // A full bus can't be tapped in the list, but its form can still be
        // reached (by an old link, or seats selling out meanwhile) and
        // explains why it can't be booked.
        await _pumpLargeText(tester);
        // Completes only when the form closes.
        unawaited(
          GoRouter.of(tester.element(find.byType(TripSearchScreen))).push(
            '/book?route=NLK-PMB&date=2026-12-24&trip=${SeedTrips.full.value}',
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(BookingScreen), findsOneWidget);
        expect(find.text(_l10n(tester).busFullNotice), findsOneWidget);
        await _scrollThrough(tester);
      });

      testWidgets('a failed booking', (tester) async {
        final api = await _pumpLargeText(tester);
        await _openBooking(tester, SeedTrips.tenLeft);
        await tester.enterText(find.byKey(BookingFormKeys.name), 'Ravi Kumar');
        await tester.enterText(find.byKey(BookingFormKeys.phone), '9123456789');
        api.failureRate = 1;
        await tester.ensureVisible(find.byKey(BookingFormKeys.submit));
        await tester.tap(find.byKey(BookingFormKeys.submit));
        await tester.pumpAndSettle();
        expect(find.byKey(BookingFormKeys.error), findsOneWidget);
        await _scrollThrough(tester);
      });

      testWidgets('My bookings, its results and the cancel dialog', (
        tester,
      ) async {
        await _pumpLargeText(tester);
        await openTab(tester, AppTabs.myBookings.key);
        await _scrollThrough(tester);
        await tester.enterText(
          find.byKey(MyBookingsScreen.phoneFieldKey),
          MockSeed.demoPhone,
        );
        await tester.tap(find.byKey(MyBookingsScreen.lookupKey));
        await tester.pumpAndSettle();
        await _scrollThrough(tester);

        final cancel = find.byKey(
          MyBookingsScreen.cancelKey(BookingId('TDB-100002')),
        );
        await _scrollToAndTap(tester, cancel);
        expect(find.byType(AlertDialog), findsOneWidget);
      });

      testWidgets('My bookings with none found', (tester) async {
        await _pumpLargeText(tester);
        await openTab(tester, AppTabs.myBookings.key);
        await tester.enterText(
          find.byKey(MyBookingsScreen.phoneFieldKey),
          '9000000001',
        );
        await tester.tap(find.byKey(MyBookingsScreen.lookupKey));
        await tester.pumpAndSettle();
        await _scrollThrough(tester);
      });

      testWidgets('Settings', (tester) async {
        await _pumpLargeText(tester);
        await openTab(tester, AppTabs.settings.key);
        // Segments would clip their labels at this size: the theme choices
        // are listed instead, and still work.
        expect(find.byType(SegmentedButton<ThemePreference>), findsNothing);
        await _scrollToAndTap(
          tester,
          find.byType(RadioListTile<ThemePreference>).last,
        );
        expect(
          Theme.of(tester.element(find.byType(SettingsScreen))).brightness,
          Brightness.dark,
        );
        await _scrollThrough(tester);
      });
    });
  }
}
