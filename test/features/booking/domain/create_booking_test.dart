import 'package:flutter_test/flutter_test.dart';
import 'package:tbd_shuttle_mobile/core/domain/failures.dart';
import 'package:tbd_shuttle_mobile/core/domain/ids.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/entities/booking.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/entities/booking_request.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/repositories/booking_repository.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/usecases/create_booking.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/idempotency_key.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/passenger_name.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/phone_number.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/seat_count.dart';

final _now = DateTime.utc(2026, 12, 23, 6, 30);
final _trip = TripId('NLK-PMB-20261224-2000');
final _otherTrip = TripId('CGN-PMB-20261224-2000');

BookingRequest _request({TripId? trip, int seats = 3}) => BookingRequest(
  tripId: trip ?? _trip,
  passengerName: PassengerName('Ravi Kumar'),
  phone: PhoneNumber('9123456789'),
  seats: SeatCount(seats),
);

Booking _booking(BookingRequest r) => Booking(
  id: BookingId('TDB-100001'),
  tripId: r.tripId,
  routeId: RouteId('NLK-PMB'),
  origin: 'Nilakkal',
  destination: 'Pamba',
  departure: _now.add(const Duration(days: 1)),
  passengerName: r.passengerName,
  phone: r.phone,
  seats: r.seats.value,
  status: BookingStatus.confirmed,
  createdAt: _now,
);

/// Answers each call with the next scripted outcome and records the keys.
class _ScriptedRepository implements BookingRepository {
  _ScriptedRepository(this.outcomes);

  /// null means "book it"; a Failure is thrown.
  final List<Failure?> outcomes;
  final keys = <IdempotencyKey>[];

  @override
  Future<Booking> createBooking(
    BookingRequest request,
    IdempotencyKey key,
  ) async {
    keys.add(key);
    final outcome = outcomes.removeAt(0);
    if (outcome != null) throw outcome;
    return _booking(request);
  }

  @override
  Future<List<Booking>> getBookings(PhoneNumber phone) =>
      throw UnimplementedError();

  @override
  Future<Booking> cancelBooking(BookingId bookingId) =>
      throw UnimplementedError();
}

void main() {
  late int generated;
  IdempotencyKey nextKey() => IdempotencyKey('attempt-${++generated}');

  setUp(() => generated = 0);

  CreateBooking build(_ScriptedRepository repository) =>
      CreateBooking(repository, newKey: nextKey);

  test('each successful booking gets its own key', () async {
    final repository = _ScriptedRepository([null, null]);
    final create = build(repository);

    await create(_request());
    await create(_request());

    expect(repository.keys.map((k) => k.value), ['attempt-1', 'attempt-2']);
  });

  test('after no answer, the retry re-sends the same key', () async {
    final repository = _ScriptedRepository([const NetworkFailure(), null]);
    final create = build(repository);

    await expectLater(create(_request()), throwsA(isA<NetworkFailure>()));
    final booking = await create(_request());

    expect(booking.seats, 3);
    expect(repository.keys.map((k) => k.value), ['attempt-1', 'attempt-1']);
  });

  test('an unreadable answer is treated like no answer', () async {
    final repository = _ScriptedRepository([
      const UnexpectedFailure('bad json'),
      null,
    ]);
    final create = build(repository);

    await expectLater(create(_request()), throwsA(isA<UnexpectedFailure>()));
    await create(_request());

    expect(repository.keys.map((k) => k.value), ['attempt-1', 'attempt-1']);
  });

  test('the key survives several unanswered attempts, and is dropped once '
      'one is booked', () async {
    final repository = _ScriptedRepository([
      const NetworkFailure(),
      const NetworkFailure(),
      null,
      null,
    ]);
    final create = build(repository);

    for (var i = 0; i < 2; i++) {
      await expectLater(create(_request()), throwsA(isA<NetworkFailure>()));
    }
    await create(_request());
    await create(_request());

    expect(repository.keys.map((k) => k.value), [
      'attempt-1',
      'attempt-1',
      'attempt-1',
      'attempt-2',
    ]);
  });

  test('the key is kept even if the pilgrim edits the details, so the '
      'server can spot the earlier booking', () async {
    final repository = _ScriptedRepository([
      const NetworkFailure(),
      BookingAlreadyPlacedFailure(bookingId: BookingId('TDB-100001'), seats: 3),
      null,
    ]);
    final create = build(repository);

    await expectLater(create(_request()), throwsA(isA<NetworkFailure>()));
    await expectLater(
      create(_request(seats: 2)),
      throwsA(
        isA<BookingAlreadyPlacedFailure>().having((f) => f.seats, 'seats', 3),
      ),
    );
    // The conflict is an answer: a deliberate new booking gets a new key.
    await create(_request(seats: 2));

    expect(repository.keys.map((k) => k.value), [
      'attempt-1',
      'attempt-1',
      'attempt-2',
    ]);
  });

  test('a rejection from the server drops the key', () async {
    final repository = _ScriptedRepository([
      const InsufficientSeatsFailure(remainingSeats: 2),
      null,
    ]);
    final create = build(repository);

    await expectLater(
      create(_request()),
      throwsA(isA<InsufficientSeatsFailure>()),
    );
    await create(_request(seats: 2));

    expect(repository.keys.map((k) => k.value), ['attempt-1', 'attempt-2']);
  });

  test('unanswered attempts are tracked per trip', () async {
    final repository = _ScriptedRepository([
      const NetworkFailure(),
      null,
      null,
    ]);
    final create = build(repository);

    await expectLater(create(_request()), throwsA(isA<NetworkFailure>()));
    await create(_request(trip: _otherTrip));
    await create(_request());

    expect(repository.keys.map((k) => k.value), [
      'attempt-1',
      'attempt-2',
      'attempt-1',
    ]);
  });

  test('uses random UUID keys by default', () async {
    final repository = _ScriptedRepository([null]);
    await CreateBooking(repository)(_request());
    expect(repository.keys.single.value, hasLength(36));
  });
}
