import 'package:flutter_test/flutter_test.dart';
import 'package:tbd_shuttle_mobile/api/mock_shuttle_api.dart';
import 'package:tbd_shuttle_mobile/core/domain/failures.dart';
import 'package:tbd_shuttle_mobile/core/domain/ids.dart';
import 'package:tbd_shuttle_mobile/core/domain/service_date.dart';
import 'package:tbd_shuttle_mobile/features/trips/data/repositories/trip_repository_impl.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/entities/trip.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/usecases/get_trips.dart';

final _now = DateTime.utc(2026, 12, 23, 6, 30); // 12:00 IST

void main() {
  late MockShuttleApi api;
  late TripRepositoryImpl repository;

  setUp(() {
    api = MockShuttleApi.reliable(clock: () => _now);
    repository = TripRepositoryImpl(api);
  });

  test('maps routes to domain entities', () async {
    final routes = await repository.getRoutes();
    final nilakkal = routes.firstWhere((r) => r.id == RouteId('NLK-PMB'));
    expect(nilakkal.origin, 'Nilakkal');
    expect(nilakkal.typicalDuration, const Duration(minutes: 45));
  });

  test('GetTrips returns that IST day, sorted, with availability', () async {
    final today = ServiceDate.ofInstant(_now);
    final trips = await GetTrips(repository)(RouteId('NLK-PMB'), today);

    expect(trips, isNotEmpty);
    expect(trips.every((t) => today.contains(t.departure)), isTrue);
    final statuses = trips.map((t) => t.availabilityAt(_now)).toSet();
    expect(statuses, containsAll(TripAvailability.values));
  });

  test('translates network errors into NetworkFailure', () async {
    api.failureRate = 1;
    await expectLater(
      repository.getRoutes(),
      throwsA(
        isA<NetworkFailure>().having((f) => f.isRetryable, 'retryable', true),
      ),
    );
  });

  test('translates unknown route into NotFoundFailure', () async {
    await expectLater(
      repository.getTrips(RouteId('AAA-BBB'), ServiceDate(2026, 12, 23)),
      throwsA(isA<NotFoundFailure>()),
    );
  });

  test('Trip caps bookable seats by remaining seats and per-booking limit', () {
    final trip = Trip(
      id: TripId('t'),
      routeId: RouteId('NLK-PMB'),
      departure: _now.add(const Duration(hours: 2)),
      capacity: 49,
      remainingSeats: 4,
    );
    expect(trip.maxBookableSeats(_now, perBookingLimit: 10), 4);
    expect(
      trip.withRemainingSeats(30).maxBookableSeats(_now, perBookingLimit: 10),
      10,
    );
    expect(trip.maxBookableSeats(trip.departure, perBookingLimit: 10), 0);
  });
}
