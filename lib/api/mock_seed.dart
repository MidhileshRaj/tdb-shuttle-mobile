import 'dart:math';

import 'package:tbd_shuttle_mobile/api/dtos.dart';

/// Initial data for [MockShuttleApi], generated relative to "now".
class MockSeedData {
  const MockSeedData({
    required this.routes,
    required this.trips,
    required this.bookings,
  });

  final List<RouteDto> routes;
  final List<TripDto> trips;
  final List<BookingDto> bookings;
}

class _RouteSpec {
  const _RouteSpec(this.route, this.capacity, this.departuresIst);

  final RouteDto route;
  final int capacity;

  /// Daily departures as (hour, minute) in IST.
  final List<(int, int)> departuresIst;
}

/// Deterministic seed data generator.
///
/// - 4 routes between base camps and Pamba.
/// - Trips from yesterday through 6 days ahead (IST), so "next 7 days" is
///   covered and departed trips always exist (yesterday + today's past slots).
/// - On every route/day the 3rd-from-last trip has exactly 10 seats left and
///   the 2nd-from-last is full, so acceptance scenarios are reproducible.
/// - A demo pilgrim ([demoPhone]) owns past, upcoming and cancelled bookings.
abstract final class MockSeed {
  static const String demoPhone = '9876543210';
  static const String demoName = 'Ayyappa Das';
  static const Duration _ist = Duration(hours: 5, minutes: 30);

  static final List<_RouteSpec> _routes = [
    _RouteSpec(
      const RouteDto(
        id: 'NLK-PMB',
        origin: 'Nilakkal',
        destination: 'Pamba',
        distanceKm: 22,
        durationMinutes: 45,
      ),
      49,
      [for (var h = 4; h <= 22; h++) (h, 0)],
    ),
    _RouteSpec(
      const RouteDto(
        id: 'PMB-NLK',
        origin: 'Pamba',
        destination: 'Nilakkal',
        distanceKm: 22,
        durationMinutes: 45,
      ),
      49,
      [for (var h = 5; h <= 23; h++) (h, 0)],
    ),
    _RouteSpec(
      const RouteDto(
        id: 'ERM-PMB',
        origin: 'Erumely',
        destination: 'Pamba',
        distanceKm: 52,
        durationMinutes: 100,
      ),
      52,
      [for (var h = 5; h <= 21; h += 2) (h, 0)],
    ),
    _RouteSpec(
      const RouteDto(
        id: 'CGN-PMB',
        origin: 'Chengannur',
        destination: 'Pamba',
        distanceKm: 93,
        durationMinutes: 150,
      ),
      52,
      const [(4, 30), (8, 30), (12, 30), (16, 30), (20, 30)],
    ),
  ];

  static MockSeedData generate({required DateTime now, int seed = 2026}) {
    final random = Random(seed);
    final istNow = now.toUtc().add(_ist);
    final today = DateTime.utc(istNow.year, istNow.month, istNow.day);

    final trips = <String, TripDto>{};
    for (final spec in _routes) {
      for (var dayOffset = -1; dayOffset <= 6; dayOffset++) {
        final day = today.add(Duration(days: dayOffset));
        for (var i = 0; i < spec.departuresIst.length; i++) {
          final (hour, minute) = spec.departuresIst[i];
          final departure = DateTime.utc(
            day.year,
            day.month,
            day.day,
            hour,
            minute,
          ).subtract(_ist);
          final id = '${spec.route.id}-${_stamp(day, hour, minute)}';
          trips[id] = TripDto(
            id: id,
            routeId: spec.route.id,
            departureUtc: departure,
            capacity: spec.capacity,
            remainingSeats: _remainingSeats(
              i,
              spec.departuresIst.length,
              spec.capacity,
              random,
            ),
          );
        }
      }
    }

    final bookings = <BookingDto>[];
    var bookingNumber = 100001;
    void addBooking({
      required String routeId,
      required int dayOffset,
      required int slot,
      required int seats,
      BookingStatusDto status = BookingStatusDto.confirmed,
    }) {
      final spec = _routes.firstWhere((s) => s.route.id == routeId);
      final day = today.add(Duration(days: dayOffset));
      final (hour, minute) = spec.departuresIst[slot];
      final tripId = '$routeId-${_stamp(day, hour, minute)}';
      var trip = trips[tripId]!;
      if (status == BookingStatusDto.confirmed) {
        final available = max(trip.remainingSeats, seats);
        trip = trip.copyWith(remainingSeats: available - seats);
        trips[tripId] = trip;
      }
      bookings.add(
        BookingDto(
          id: 'TDB-${bookingNumber++}',
          tripId: tripId,
          routeId: routeId,
          origin: spec.route.origin,
          destination: spec.route.destination,
          departureUtc: trip.departureUtc,
          passengerName: demoName,
          phone: demoPhone,
          seats: seats,
          status: status,
          createdAtUtc: now.toUtc().subtract(Duration(days: 2 - dayOffset)),
        ),
      );
    }

    addBooking(routeId: 'NLK-PMB', dayOffset: -1, slot: 4, seats: 2);
    addBooking(routeId: 'NLK-PMB', dayOffset: 1, slot: 5, seats: 3);
    addBooking(
      routeId: 'ERM-PMB',
      dayOffset: 2,
      slot: 3,
      seats: 1,
      status: BookingStatusDto.cancelled,
    );

    return MockSeedData(
      routes: [for (final s in _routes) s.route],
      trips: trips.values.toList(),
      bookings: bookings,
    );
  }

  /// The 3rd-from-last trip of each day has exactly 10 seats left and the
  /// 2nd-from-last is full. Evening slots stay upcoming for most of the day,
  /// so these demo cases are visible and bookable, not already departed.
  static int _remainingSeats(
    int slotIndex,
    int slotCount,
    int capacity,
    Random random,
  ) {
    if (slotIndex == slotCount - 3) return 10;
    if (slotIndex == slotCount - 2) return 0;
    final roll = random.nextDouble();
    if (roll < 0.10) return 0;
    if (roll < 0.30) return 1 + random.nextInt(5);
    return 6 + random.nextInt(capacity - 5);
  }

  static String _stamp(DateTime day, int hour, int minute) =>
      '${day.year}${_two(day.month)}${_two(day.day)}-${_two(hour)}${_two(minute)}';

  static String _two(int v) => v.toString().padLeft(2, '0');
}
