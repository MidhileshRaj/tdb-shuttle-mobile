// Times and dates are shown in IST whatever the phone's time zone: these
// inputs are UTC instants (and a local one), and the results must not depend
// on the machine running the test.
import 'package:flutter_test/flutter_test.dart';
import 'package:tbd_shuttle_mobile/core/domain/service_date.dart';
import 'package:tbd_shuttle_mobile/core/presentation/formatters.dart';

void main() {
  group('AppFormat shows IST', () {
    test('a UTC instant is shown at its IST time', () {
      // 03:30 UTC is 9:00 AM in India.
      expect(AppFormat.time(DateTime.utc(2026, 12, 24, 3, 30)), '9:00 AM');
      expect(AppFormat.time(DateTime.utc(2026, 12, 24, 14, 30)), '8:00 PM');
    });

    test('the same instant in local time gives the same IST time', () {
      final instant = DateTime.utc(2026, 12, 24, 3, 30);
      expect(AppFormat.time(instant.toLocal()), '9:00 AM');
    });

    test('after 18:30 UTC it is already the next day in India', () {
      final lateUtc = DateTime.utc(2026, 12, 23, 19);
      expect(AppFormat.time(lateUtc), '12:30 AM');
      expect(
        AppFormat.dateLong(ServiceDate.ofInstant(lateUtc)),
        'Thursday, 24 December',
      );
    });
  });

  test('seat counts', () {
    expect(AppFormat.seats(1), '1 seat');
    expect(AppFormat.seats(3), '3 seats');
  });
}
