import 'package:flutter_test/flutter_test.dart';
import 'package:tbd_shuttle_mobile/api/api_exception.dart';
import 'package:tbd_shuttle_mobile/api/dtos.dart';
import 'package:tbd_shuttle_mobile/api/mock_seed.dart';
import 'package:tbd_shuttle_mobile/api/mock_shuttle_api.dart';

// 2026-12-23 12:00 IST.
final _now = DateTime.utc(2026, 12, 23, 6, 30);
DateTime _clock() => _now;

DateTime _day(int offset) => DateTime.utc(2026, 12, 23 + offset);

TypeMatcher<ApiException> _apiError(ApiErrorCode code) =>
    isA<ApiException>().having((e) => e.code, 'code', code);

BookingRequestDto _request(String tripId, {int seats = 1}) => BookingRequestDto(
  tripId: tripId,
  passengerName: 'Test Pilgrim',
  phone: '9123456789',
  seats: seats,
);

void main() {
  late MockShuttleApi api;

  setUp(() => api = MockShuttleApi.reliable(clock: _clock));

  group('seed data', () {
    test('has at least 3 routes', () async {
      expect((await api.getRoutes()).length, greaterThanOrEqualTo(3));
    });

    test('every route has trips for today and the next 6 days', () async {
      for (final route in await api.getRoutes()) {
        for (var d = 0; d <= 6; d++) {
          expect(
            await api.getTrips(route.id, _day(d)),
            isNotEmpty,
            reason: '${route.id} on day +$d',
          );
        }
      }
    });

    test('includes full and departed trips', () async {
      final today = await api.getTrips('NLK-PMB', _day(0));
      expect(today.any((t) => t.remainingSeats == 0), isTrue);
      expect(today.any((t) => !t.departureUtc.isAfter(_now)), isTrue);
      expect(today.any((t) => t.departureUtc.isAfter(_now)), isTrue);
    });

    test('trips are sorted and belong to the requested IST day', () async {
      final trips = await api.getTrips('CGN-PMB', _day(1));
      final ist = [
        for (final t in trips)
          t.departureUtc.add(const Duration(hours: 5, minutes: 30)),
      ];
      expect(ist.every((d) => d.day == 24 && d.month == 12), isTrue);
      expect(ist.first.hour, 4);
      expect(ist.first.minute, 30);
      for (var i = 1; i < trips.length; i++) {
        expect(
          trips[i].departureUtc.isAfter(trips[i - 1].departureUtc),
          isTrue,
        );
      }
    });

    test('demo pilgrim has past, upcoming and cancelled bookings', () async {
      final bookings = await api.getBookings(MockSeed.demoPhone);
      expect(bookings, hasLength(3));
      expect(bookings.any((b) => !b.departureUtc.isAfter(_now)), isTrue);
      expect(
        bookings.any((b) => b.status == BookingStatusDto.cancelled),
        isTrue,
      );
    });

    test('unknown route is not found', () {
      expect(
        api.getTrips('XXX-YYY', _day(0)),
        throwsA(_apiError(ApiErrorCode.notFound)),
      );
    });
  });

  group('createBooking', () {
    Future<TripDto> tomorrowTrip(bool Function(TripDto) where) async =>
        (await api.getTrips('NLK-PMB', _day(1))).firstWhere(where);

    test('booking 3 of 10 remaining seats leaves 7', () async {
      final trip = await tomorrowTrip((t) => t.remainingSeats == 10);
      final booking = await api.createBooking(_request(trip.id, seats: 3));

      expect(booking.seats, 3);
      expect(booking.status, BookingStatusDto.confirmed);
      final after = await tomorrowTrip((t) => t.id == trip.id);
      expect(after.remainingSeats, 7);
      expect(await api.getBookings('9123456789'), hasLength(1));
    });

    test('rejects more seats than remain', () async {
      final trip = await tomorrowTrip((t) => t.remainingSeats == 10);
      await expectLater(
        api.createBooking(_request(trip.id, seats: 11)),
        throwsA(_apiError(ApiErrorCode.badRequest)),
      );
      final small = await tomorrowTrip(
        (t) => t.remainingSeats > 0 && t.remainingSeats < 5,
      );
      await expectLater(
        api.createBooking(_request(small.id, seats: small.remainingSeats + 1)),
        throwsA(
          _apiError(ApiErrorCode.insufficientSeats).having(
            (e) => e.details['remainingSeats'],
            'remainingSeats',
            small.remainingSeats,
          ),
        ),
      );
    });

    test('rejects full and departed trips', () async {
      final full = await tomorrowTrip((t) => t.remainingSeats == 0);
      await expectLater(
        api.createBooking(_request(full.id)),
        throwsA(_apiError(ApiErrorCode.insufficientSeats)),
      );
      final departed = (await api.getTrips('NLK-PMB', _day(0))).firstWhere(
        (t) => !t.departureUtc.isAfter(_now) && t.remainingSeats > 0,
      );
      await expectLater(
        api.createBooking(_request(departed.id)),
        throwsA(_apiError(ApiErrorCode.tripDeparted)),
      );
    });

    test('validates input', () async {
      final trip = await tomorrowTrip((t) => t.remainingSeats == 10);
      for (final bad in [
        _request(trip.id, seats: 0),
        BookingRequestDto(
          tripId: trip.id,
          passengerName: ' ',
          phone: '9123456789',
          seats: 1,
        ),
        BookingRequestDto(
          tripId: trip.id,
          passengerName: 'A B',
          phone: '12345',
          seats: 1,
        ),
      ]) {
        await expectLater(
          api.createBooking(bad),
          throwsA(_apiError(ApiErrorCode.badRequest)),
        );
      }
      await expectLater(
        api.createBooking(_request('nope')),
        throwsA(_apiError(ApiErrorCode.notFound)),
      );
    });
  });

  group('cancelBooking', () {
    test('releases seats and cannot be repeated', () async {
      final trip = (await api.getTrips(
        'NLK-PMB',
        _day(1),
      )).firstWhere((t) => t.remainingSeats == 10);
      final booking = await api.createBooking(_request(trip.id, seats: 4));

      final cancelled = await api.cancelBooking(booking.id);
      expect(cancelled.status, BookingStatusDto.cancelled);
      final after = (await api.getTrips(
        'NLK-PMB',
        _day(1),
      )).firstWhere((t) => t.id == trip.id);
      expect(after.remainingSeats, 10);

      await expectLater(
        api.cancelBooking(booking.id),
        throwsA(_apiError(ApiErrorCode.alreadyCancelled)),
      );
    });

    test('rejects departed bookings and unknown ids', () async {
      final departed = (await api.getBookings(
        MockSeed.demoPhone,
      )).firstWhere((b) => !b.departureUtc.isAfter(_now));
      await expectLater(
        api.cancelBooking(departed.id),
        throwsA(_apiError(ApiErrorCode.tripDeparted)),
      );
      await expectLater(
        api.cancelBooking('TDB-0'),
        throwsA(_apiError(ApiErrorCode.notFound)),
      );
    });
  });

  group('unreliable network', () {
    test('failure rate 1.0 always fails and never mutates state', () async {
      final trip = (await api.getTrips(
        'NLK-PMB',
        _day(1),
      )).firstWhere((t) => t.remainingSeats == 10);
      api.failureRate = 1;
      await expectLater(
        api.getRoutes(),
        throwsA(_apiError(ApiErrorCode.network)),
      );
      await expectLater(
        api.createBooking(_request(trip.id, seats: 2)),
        throwsA(_apiError(ApiErrorCode.network)),
      );
      api.failureRate = 0;
      final after = (await api.getTrips(
        'NLK-PMB',
        _day(1),
      )).firstWhere((t) => t.id == trip.id);
      expect(after.remainingSeats, 10);
    });

    test('defaults to a 20% failure rate', () {
      expect(MockShuttleApi().failureRate, 0.2);
    });

    test('rejects failure rates outside 0..1', () {
      expect(() => api.failureRate = 1.5, throwsArgumentError);
      expect(() => api.failureRate = -0.1, throwsArgumentError);
    });

    test('default latency is between 200 and 1500 ms', () async {
      final slow = MockShuttleApi(failureRate: 0, clock: _clock);
      final watch = Stopwatch()..start();
      await slow.getRoutes();
      watch.stop();
      expect(watch.elapsedMilliseconds, greaterThanOrEqualTo(200));
      expect(watch.elapsedMilliseconds, lessThan(2000));
    });
  });
}
