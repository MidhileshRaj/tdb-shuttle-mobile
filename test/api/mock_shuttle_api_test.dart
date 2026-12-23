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

var _keys = 0;

/// A booking request; each call is a new attempt unless [key] is given.
BookingRequestDto _request(String tripId, {int seats = 1, String? key}) =>
    BookingRequestDto(
      idempotencyKey: key ?? 'attempt-${_keys++}',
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
          idempotencyKey: 'attempt-blank-name',
          tripId: trip.id,
          passengerName: ' ',
          phone: '9123456789',
          seats: 1,
        ),
        BookingRequestDto(
          idempotencyKey: 'attempt-bad-phone',
          tripId: trip.id,
          passengerName: 'A B',
          phone: '12345',
          seats: 1,
        ),
        _request(trip.id, key: 'short'),
        _request(trip.id, key: 'has spaces in it'),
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

  group('idempotency', () {
    Future<TripDto> tenLeft() async => (await api.getTrips(
      'NLK-PMB',
      _day(1),
    )).firstWhere((t) => t.remainingSeats == 10);

    Future<int> seatsLeft(String tripId) async => (await api.getTrips(
      'NLK-PMB',
      _day(1),
    )).firstWhere((t) => t.id == tripId).remainingSeats;

    test('the same key and details return the first booking, once', () async {
      final trip = await tenLeft();
      final first = await api.createBooking(
        _request(trip.id, seats: 3, key: 'attempt-same'),
      );
      final again = await api.createBooking(
        _request(trip.id, seats: 3, key: 'attempt-same'),
      );

      expect(again.id, first.id);
      expect(await seatsLeft(trip.id), 7);
      expect(await api.getBookings('9123456789'), hasLength(1));
    });

    test(
      'a replay returns the booking even after its seats sold out',
      () async {
        final trip = await tenLeft();
        final first = await api.createBooking(
          _request(trip.id, seats: 3, key: 'attempt-sold-out'),
        );
        await api.createBooking(_request(trip.id, seats: 7)); // now full

        final again = await api.createBooking(
          _request(trip.id, seats: 3, key: 'attempt-sold-out'),
        );
        expect(again.id, first.id);
      },
    );

    test('the same key with different details is a conflict that names the '
        'booking already made', () async {
      final trip = await tenLeft();
      final first = await api.createBooking(
        _request(trip.id, seats: 3, key: 'attempt-edit'),
      );

      await expectLater(
        api.createBooking(_request(trip.id, seats: 2, key: 'attempt-edit')),
        throwsA(
          _apiError(ApiErrorCode.idempotencyConflict)
              .having((e) => e.details['bookingId'], 'bookingId', first.id)
              .having((e) => e.details['seats'], 'seats', 3),
        ),
      );
      expect(await seatsLeft(trip.id), 7);
    });

    test('a rejected request does not use up its key', () async {
      final trip = await tenLeft();
      await expectLater(
        api.createBooking(_request(trip.id, seats: 11, key: 'attempt-fix')),
        throwsA(_apiError(ApiErrorCode.badRequest)),
      );

      final booking = await api.createBooking(
        _request(trip.id, seats: 2, key: 'attempt-fix'),
      );
      expect(booking.seats, 2);
    });

    test('different keys are different bookings', () async {
      final trip = await tenLeft();
      await api.createBooking(_request(trip.id, seats: 1));
      await api.createBooking(_request(trip.id, seats: 1));
      expect(await seatsLeft(trip.id), 8);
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

    test('a lost response still applied the booking; a retry with the same '
        'key returns it', () async {
      final trip = (await api.getTrips(
        'NLK-PMB',
        _day(1),
      )).firstWhere((t) => t.remainingSeats == 10);

      api.responseLossRate = 1;
      await expectLater(
        api.createBooking(_request(trip.id, seats: 3, key: 'attempt-lost')),
        throwsA(_apiError(ApiErrorCode.network)),
      );
      api.responseLossRate = 0;

      final mine = await api.getBookings('9123456789');
      expect(mine, hasLength(1), reason: 'the server did book it');

      final retry = await api.createBooking(
        _request(trip.id, seats: 3, key: 'attempt-lost'),
      );
      expect(retry.id, mine.single.id);
      final after = (await api.getTrips(
        'NLK-PMB',
        _day(1),
      )).firstWhere((t) => t.id == trip.id);
      expect(after.remainingSeats, 7);
    });

    test('defaults: 20% of requests and 10% of responses are lost', () {
      final api = MockShuttleApi();
      expect(api.failureRate, 0.2);
      expect(api.responseLossRate, 0.1);
    });

    test('rejects rates outside 0..1', () {
      expect(() => api.failureRate = 1.5, throwsArgumentError);
      expect(() => api.failureRate = -0.1, throwsArgumentError);
      expect(() => api.responseLossRate = 2, throwsArgumentError);
      expect(() => api.responseLossRate = double.nan, throwsArgumentError);
    });

    test('default latency is between 200 and 1500 ms', () async {
      final slow = MockShuttleApi(
        failureRate: 0,
        responseLossRate: 0,
        clock: _clock,
      );
      final watch = Stopwatch()..start();
      await slow.getRoutes();
      watch.stop();
      expect(watch.elapsedMilliseconds, greaterThanOrEqualTo(200));
      expect(watch.elapsedMilliseconds, lessThan(2000));
    });
  });
}
