// Every screen meets Flutter's accessibility guidelines: tap targets of at
// least 48 dp (Android) and 44 pt (iOS), a label on every tappable control,
// and readable text contrast. Checked in English and Malayalam.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tbd_shuttle_mobile/api/mock_seed.dart';
import 'package:tbd_shuttle_mobile/app/router.dart';
import 'package:tbd_shuttle_mobile/core/domain/ids.dart';
import 'package:tbd_shuttle_mobile/features/booking/presentation/screens/my_bookings_screen.dart';

import '../helpers/test_app.dart';

Future<void> _meetsGuidelines(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
}

void main() {
  for (final locale in const [Locale('en'), Locale('ml')]) {
    group('in ${locale.languageCode}', () {
      setUp(() {
        final binding = TestWidgetsFlutterBinding.instance;
        binding.platformDispatcher.localesTestValue = [locale];
        addTearDown(binding.platformDispatcher.clearLocalesTestValue);
      });

      testWidgets('Find a bus, with the day\'s buses', (tester) async {
        final semantics = tester.ensureSemantics();
        await pumpApp(tester, reliableApi());
        await tester.tap(find.byKey(SeedTrips.tomorrowChip));
        await tester.pumpAndSettle();
        await _meetsGuidelines(tester);
        semantics.dispose();
      });

      testWidgets('the booking form', (tester) async {
        final semantics = tester.ensureSemantics();
        await pumpApp(tester, reliableApi());
        await tester.tap(find.byKey(SeedTrips.tomorrowChip));
        await tester.pumpAndSettle();
        await tester.tap(tripTile(SeedTrips.tenLeft));
        await tester.pumpAndSettle();
        await _meetsGuidelines(tester);
        semantics.dispose();
      });

      testWidgets('My bookings, and the cancel dialog', (tester) async {
        final semantics = tester.ensureSemantics();
        await pumpApp(tester, reliableApi());
        await openTab(tester, AppTabs.myBookings.key);
        await tester.enterText(
          find.byKey(MyBookingsScreen.phoneFieldKey),
          MockSeed.demoPhone,
        );
        await tester.tap(find.byKey(MyBookingsScreen.lookupKey));
        await tester.pumpAndSettle();
        await _meetsGuidelines(tester);

        await tester.tap(
          find.byKey(MyBookingsScreen.cancelKey(BookingId('TDB-100002'))),
        );
        await tester.pumpAndSettle();
        await _meetsGuidelines(tester);
        semantics.dispose();
      });

      testWidgets('Settings', (tester) async {
        final semantics = tester.ensureSemantics();
        await pumpApp(tester, reliableApi());
        await openTab(tester, AppTabs.settings.key);
        await _meetsGuidelines(tester);
        semantics.dispose();
      });
    });
  }
}
