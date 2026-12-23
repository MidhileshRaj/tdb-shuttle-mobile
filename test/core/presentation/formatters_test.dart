// Times and dates are shown in IST whatever the phone's time zone, in the
// app's language. The inputs are UTC instants (and a local one), so the
// results don't depend on the machine running the test.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:tbd_shuttle_mobile/core/domain/service_date.dart';
import 'package:tbd_shuttle_mobile/core/presentation/formatters.dart';
import 'package:tbd_shuttle_mobile/core/presentation/l10n/l10n.dart';

void main() {
  // In the app, flutter_localizations loads these; a unit test does it here.
  late AppFormat english;
  late AppFormat malayalam;
  setUpAll(() async {
    await initializeDateFormatting('ml');
    english = AppFormat(lookupAppLocalizations(const Locale('en')));
    malayalam = AppFormat(lookupAppLocalizations(const Locale('ml')));
  });
  final today = ServiceDate(2026, 12, 23);

  group('IST', () {
    test('a UTC instant is shown at its IST time', () {
      // 03:30 UTC is 9:00 AM in India.
      expect(english.time(DateTime.utc(2026, 12, 24, 3, 30)), '9:00 AM');
      expect(english.time(DateTime.utc(2026, 12, 24, 14, 30)), '8:00 PM');
      expect(english.timeIst(DateTime.utc(2026, 12, 24, 3, 30)), '9:00 AM IST');
    });

    test('the same instant in local time gives the same IST time', () {
      final instant = DateTime.utc(2026, 12, 24, 3, 30);
      expect(english.time(instant.toLocal()), '9:00 AM');
    });

    test('after 18:30 UTC it is already the next day in India', () {
      final lateUtc = DateTime.utc(2026, 12, 23, 19);
      expect(english.time(lateUtc), '12:30 AM');
      expect(
        english.dateLong(ServiceDate.ofInstant(lateUtc)),
        'Thursday, 24 December',
      );
    });
  });

  group('English', () {
    test('dates and day labels', () {
      expect(english.dateShort(ServiceDate(2026, 12, 24)), 'Thu, 24 Dec');
      expect(english.dayLabel(today, today), 'Today');
      expect(english.dayLabel(today.addDays(1), today), 'Tomorrow');
      expect(english.dayLabel(today.addDays(3), today), 'Sat 26 Dec');
    });

    test('seat counts', () {
      expect(english.seats(1), '1 seat');
      expect(english.seats(3), '3 seats');
    });
  });

  group('Malayalam', () {
    test('dates follow the language', () {
      expect(
        malayalam.dateLong(ServiceDate(2026, 12, 24)),
        'വ്യാഴാഴ്‌ച, 24 ഡിസംബർ',
      );
      expect(malayalam.dayLabel(today, today), 'ഇന്ന്');
      expect(malayalam.dayLabel(today.addDays(1), today), 'നാളെ');
    });

    test('times are still in IST', () {
      expect(
        malayalam.timeIst(DateTime.utc(2026, 12, 24, 3, 30)),
        contains('9:00'),
      );
      expect(
        malayalam.timeIst(DateTime.utc(2026, 12, 24, 3, 30)),
        endsWith('IST'),
      );
    });

    test('seat counts', () {
      expect(malayalam.seats(1), '1 സീറ്റ്');
      expect(malayalam.seats(3), '3 സീറ്റുകൾ');
    });
  });
}
