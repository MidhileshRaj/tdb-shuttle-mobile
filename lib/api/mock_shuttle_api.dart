import 'dart:math';

import 'package:tbd_shuttle_mobile/api/api_exception.dart';
import 'package:tbd_shuttle_mobile/api/dtos.dart';
import 'package:tbd_shuttle_mobile/api/mock_seed.dart';
import 'package:tbd_shuttle_mobile/api/shuttle_api.dart';

/// In-memory backend that behaves like a real, unreliable network.
///
/// Every call takes a random [minLatency]..[maxLatency] (200–1500 ms), split
/// into the trip to the server and the trip back:
///
/// 1. On the way there the request is lost at [failureRate] (default 20%).
///    The server never saw it, so nothing changed.
/// 2. The server applies the request atomically against in-memory state.
/// 3. On the way back the response is lost at [responseLossRate] (default
///    10%). The server **did** apply the request, but the client only sees
///    a network error. This is the case idempotency keys exist for.
///
/// `createBooking` is idempotent: a request carrying an idempotency key the
/// server has already seen returns the booking made the first time, without
/// taking more seats. The same key with different booking details is
/// rejected with [ApiErrorCode.idempotencyConflict].
class MockShuttleApi implements ShuttleApi {
  MockShuttleApi({
    double failureRate = defaultFailureRate,
    double responseLossRate = defaultResponseLossRate,
    this.minLatency = const Duration(milliseconds: 200),
    this.maxLatency = const Duration(milliseconds: 1500),
    Random? random,
    DateTime Function()? clock,
  }) : assert(minLatency <= maxLatency, 'minLatency must be <= maxLatency'),
       _random = random ?? Random(),
       _clock = clock ?? DateTime.now {
    this.failureRate = failureRate;
    this.responseLossRate = responseLossRate;
    final seed = MockSeed.generate(now: _clock());
    for (final r in seed.routes) {
      _routes[r.id] = r;
    }
    for (final t in seed.trips) {
      _trips[t.id] = t;
    }
    for (final b in seed.bookings) {
      _bookings[b.id] = b;
    }
    _nextBookingNumber = 100001 + seed.bookings.length;
  }

  /// No latency, no failures: for tests that are not about unreliability.
  factory MockShuttleApi.reliable({DateTime Function()? clock}) =>
      MockShuttleApi(
        failureRate: 0,
        responseLossRate: 0,
        minLatency: Duration.zero,
        maxLatency: Duration.zero,
        clock: clock,
      );

  static const double defaultFailureRate = 0.2;
  static const double defaultResponseLossRate = 0.1;
  static const int maxSeatsPerBooking = 10;
  static final RegExp _phonePattern = RegExp(r'^[6-9]\d{9}$');
  static final RegExp _idempotencyKeyPattern = RegExp(r'^[A-Za-z0-9_-]{8,64}$');

  final Duration minLatency;
  final Duration maxLatency;
  final Random _random;
  final DateTime Function() _clock;

  final Map<String, RouteDto> _routes = {};
  final Map<String, TripDto> _trips = {};
  final Map<String, BookingDto> _bookings = {};

  /// Idempotency key → what the first request with that key created.
  final Map<String, _IdempotencyRecord> _idempotency = {};
  late int _nextBookingNumber;

  double _failureRate = defaultFailureRate;
  double _responseLossRate = defaultResponseLossRate;

  /// Probability (0.0–1.0) that a request is lost before reaching the
  /// server: the call fails with a network error and changes nothing.
  double get failureRate => _failureRate;
  set failureRate(double value) => _failureRate = _rate(value, 'failureRate');

  /// Probability (0.0–1.0) that the server applies a request but its
  /// response is lost: the call fails with a network error although the
  /// change (e.g. a booking) was made.
  double get responseLossRate => _responseLossRate;
  set responseLossRate(double value) =>
      _responseLossRate = _rate(value, 'responseLossRate');

  static double _rate(double value, String name) {
    if (value.isNaN || value < 0 || value > 1) {
      throw ArgumentError.value(value, name, 'Must be within 0..1');
    }
    return value;
  }

  // ---------------------------------------------------------------- API ---

  @override
  Future<List<RouteDto>> getRoutes() =>
      _simulate(() => List.unmodifiable(_routes.values));

  @override
  Future<List<TripDto>> getTrips(String routeId, DateTime date) =>
      _simulate(() {
        if (!_routes.containsKey(routeId)) {
          throw ApiException(ApiErrorCode.notFound, 'Unknown route $routeId');
        }
        final trips =
            _trips.values
                .where(
                  (t) =>
                      t.routeId == routeId &&
                      _sameIstDay(
                        t.departureUtc,
                        date.year,
                        date.month,
                        date.day,
                      ),
                )
                .toList()
              ..sort((a, b) => a.departureUtc.compareTo(b.departureUtc));
        return List.unmodifiable(trips);
      });

  @override
  Future<BookingDto> createBooking(BookingRequestDto request) => _simulate(() {
    final key = request.idempotencyKey;
    if (!_idempotencyKeyPattern.hasMatch(key)) {
      throw const ApiException(
        ApiErrorCode.badRequest,
        'Idempotency key must be 8-64 letters, digits, - or _',
      );
    }
    final name = request.passengerName.trim();
    final fingerprint = [
      request.tripId,
      name,
      request.phone,
      request.seats,
    ].join('|');

    // A key seen before: replay the first result, never book again.
    final previous = _idempotency[key];
    if (previous != null) {
      final booking = _bookings[previous.bookingId]!;
      if (previous.fingerprint == fingerprint) return booking;
      throw ApiException(
        ApiErrorCode.idempotencyConflict,
        'Idempotency key already used for booking ${booking.id}',
        details: {'bookingId': booking.id, 'seats': booking.seats},
      );
    }

    if (name.isEmpty) {
      throw const ApiException(ApiErrorCode.badRequest, 'Name is required');
    }
    if (!_phonePattern.hasMatch(request.phone)) {
      throw const ApiException(ApiErrorCode.badRequest, 'Invalid phone');
    }
    if (request.seats < 1 || request.seats > maxSeatsPerBooking) {
      throw const ApiException(ApiErrorCode.badRequest, 'Invalid seats');
    }
    final trip = _trips[request.tripId];
    if (trip == null) {
      throw ApiException(
        ApiErrorCode.notFound,
        'Unknown trip ${request.tripId}',
      );
    }
    if (!trip.departureUtc.isAfter(_clock())) {
      throw const ApiException(ApiErrorCode.tripDeparted, 'Trip has departed');
    }
    if (request.seats > trip.remainingSeats) {
      throw ApiException(
        ApiErrorCode.insufficientSeats,
        'Only ${trip.remainingSeats} seats left',
        details: {'remainingSeats': trip.remainingSeats},
      );
    }

    _trips[trip.id] = trip.copyWith(
      remainingSeats: trip.remainingSeats - request.seats,
    );
    final route = _routes[trip.routeId]!;
    final booking = BookingDto(
      id: 'TDB-${_nextBookingNumber++}',
      tripId: trip.id,
      routeId: route.id,
      origin: route.origin,
      destination: route.destination,
      departureUtc: trip.departureUtc,
      passengerName: name,
      phone: request.phone,
      seats: request.seats,
      status: BookingStatusDto.confirmed,
      createdAtUtc: _clock().toUtc(),
    );
    _bookings[booking.id] = booking;
    // Recorded in the same atomic step as the booking: a key is either
    // unused or bound to exactly one booking. Rejected requests record
    // nothing, so a corrected retry with the same key can still succeed.
    _idempotency[key] = _IdempotencyRecord(fingerprint, booking.id);
    return booking;
  });

  @override
  Future<List<BookingDto>> getBookings(String phone) => _simulate(() {
    final bookings = _bookings.values.where((b) => b.phone == phone).toList()
      ..sort((a, b) => a.departureUtc.compareTo(b.departureUtc));
    return List.unmodifiable(bookings);
  });

  @override
  Future<BookingDto> cancelBooking(String bookingId) => _simulate(() {
    final booking = _bookings[bookingId];
    if (booking == null) {
      throw ApiException(ApiErrorCode.notFound, 'Unknown booking $bookingId');
    }
    if (booking.status == BookingStatusDto.cancelled) {
      throw const ApiException(
        ApiErrorCode.alreadyCancelled,
        'Booking already cancelled',
      );
    }
    if (!booking.departureUtc.isAfter(_clock())) {
      throw const ApiException(ApiErrorCode.tripDeparted, 'Trip has departed');
    }
    final trip = _trips[booking.tripId];
    if (trip != null) {
      _trips[trip.id] = trip.copyWith(
        remainingSeats: min(trip.capacity, trip.remainingSeats + booking.seats),
      );
    }
    final cancelled = booking.copyWith(status: BookingStatusDto.cancelled);
    _bookings[bookingId] = cancelled;
    return cancelled;
  });

  // ------------------------------------------------------------ helpers ---

  /// One round trip: request travels, server handles it, response travels.
  Future<T> _simulate<T>(T Function() handler) async {
    final latency = _nextLatency();
    final there = latency ~/ 2;
    await Future<void>.delayed(there);
    if (_failureRate > 0 && _random.nextDouble() < _failureRate) {
      throw const ApiException(
        ApiErrorCode.network,
        'Simulated network failure',
      );
    }

    // The server handles the request now; errors travel back like results.
    final back = latency - there;
    final T result;
    try {
      result = handler();
    } on ApiException {
      if (back > Duration.zero) await Future<void>.delayed(back);
      rethrow;
    }

    // With zero latency a call still waits exactly one timer tick, as tests
    // that check intermediate states expect.
    if (back > Duration.zero) await Future<void>.delayed(back);
    if (_responseLossRate > 0 && _random.nextDouble() < _responseLossRate) {
      throw const ApiException(
        ApiErrorCode.network,
        'Simulated lost response (the server applied the request)',
      );
    }
    return result;
  }

  Duration _nextLatency() {
    final span = maxLatency.inMicroseconds - minLatency.inMicroseconds;
    if (span <= 0) return minLatency;
    return minLatency + Duration(microseconds: _random.nextInt(span + 1));
  }

  static bool _sameIstDay(DateTime instant, int year, int month, int day) {
    final ist = instant.toUtc().add(const Duration(hours: 5, minutes: 30));
    return ist.year == year && ist.month == month && ist.day == day;
  }
}

/// The booking an idempotency key created, and the details it was sent with.
final class _IdempotencyRecord {
  const _IdempotencyRecord(this.fingerprint, this.bookingId);

  final String fingerprint;
  final String bookingId;
}
