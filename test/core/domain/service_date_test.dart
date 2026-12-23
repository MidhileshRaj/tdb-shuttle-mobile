import 'package:flutter_test/flutter_test.dart';
import 'package:tbd_shuttle_mobile/core/domain/ids.dart';
import 'package:tbd_shuttle_mobile/core/domain/service_date.dart';

void main() {
  group('ServiceDate', () {
    test('uses the IST calendar day regardless of UTC date', () {
      // 18:29 UTC = 23:59 IST on the 23rd; 18:30 UTC = 00:00 IST on the 24th.
      expect(
        ServiceDate.ofInstant(DateTime.utc(2026, 12, 23, 18, 29)),
        ServiceDate(2026, 12, 23),
      );
      expect(
        ServiceDate.ofInstant(DateTime.utc(2026, 12, 23, 18, 30)),
        ServiceDate(2026, 12, 24),
      );
    });

    test('parses and prints yyyy-MM-dd', () {
      expect(ServiceDate.tryParse('2026-12-27'), ServiceDate(2026, 12, 27));
      expect(ServiceDate(2027, 1, 5).toIso8601(), '2027-01-05');
      for (final bad in [
        '2026-02-30',
        '2026-13-01',
        '27-12-2026',
        'abc',
        '',
        null,
      ]) {
        expect(ServiceDate.tryParse(bad), isNull, reason: '$bad');
      }
    });

    test('rejects impossible dates', () {
      expect(() => ServiceDate(2026, 2, 29), throwsArgumentError);
    });

    test('adds days across month and year boundaries', () {
      expect(ServiceDate(2026, 12, 30).addDays(3), ServiceDate(2027, 1, 2));
      expect(ServiceDate(2026, 12, 23).daysUntil(ServiceDate(2026, 12, 29)), 6);
    });

    test('atIst and contains agree', () {
      final date = ServiceDate(2026, 12, 27);
      final departure = date.atIst(5, 30);
      expect(departure, DateTime.utc(2026, 12, 27));
      expect(date.contains(departure), isTrue);
      expect(date.contains(date.atIst(23, 59)), isTrue);
      expect(date.addDays(1).contains(date.atIst(23, 59)), isFalse);
    });
  });

  group('RouteId', () {
    test('normalises case and rejects malformed codes', () {
      expect(RouteId.tryParse('nlk-pmb'), RouteId('NLK-PMB'));
      expect(RouteId.tryParse('NLK_PMB'), isNull);
      expect(RouteId.tryParse('NLK-PMB; drop'), isNull);
      expect(RouteId.tryParse(null), isNull);
    });
  });
}
