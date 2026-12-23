// P2 acceptance criterion: a slow response for an earlier selection does not
// overwrite the current one.
import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tbd_shuttle_mobile/core/domain/ids.dart';
import 'package:tbd_shuttle_mobile/core/domain/service_date.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/entities/shuttle_route.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/entities/trip.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/repositories/trip_repository.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/usecases/get_trips.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/bloc/trip_query.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/bloc/trips_bloc.dart';

final _date = ServiceDate(2026, 12, 24);
final _first = TripQuery(RouteId('NLK-PMB'), _date);
final _second = TripQuery(RouteId('CGN-PMB'), _date);

/// Each getTrips call waits until the test completes it, so the test decides
/// the order in which responses arrive.
class _ControlledRepository implements TripRepository {
  final pending = <RouteId, Completer<List<Trip>>>{};

  @override
  Future<List<Trip>> getTrips(RouteId routeId, ServiceDate date) =>
      (pending[routeId] = Completer<List<Trip>>()).future;

  void respond(TripQuery query) => pending[query.routeId]!.complete([
    Trip(
      id: TripId('${query.routeId}-trip'),
      routeId: query.routeId,
      departure: query.date.atIst(20),
      capacity: 49,
      remainingSeats: 10,
    ),
  ]);

  @override
  Future<List<ShuttleRoute>> getRoutes() => throw UnimplementedError();
}

void main() {
  late _ControlledRepository repository;

  setUp(() => repository = _ControlledRepository());

  blocTest<TripsBloc, TripsState>(
    'an older response arriving after a newer one is ignored',
    build: () => TripsBloc(GetTrips(repository)),
    act: (bloc) async {
      bloc.add(TripsRequested(_first));
      await Future<void>.delayed(Duration.zero);
      bloc.add(TripsRequested(_second));
      await Future<void>.delayed(Duration.zero);

      repository.respond(_second); // the newer selection answers first
      await Future<void>.delayed(Duration.zero);
      repository.respond(_first); // the older one arrives late
      await Future<void>.delayed(Duration.zero);
    },
    expect: () => [
      TripsState(query: _first, status: TripsStatus.loading),
      TripsState(query: _second, status: TripsStatus.loading),
      isA<TripsState>()
          .having((s) => s.query, 'query', _second)
          .having((s) => s.status, 'status', TripsStatus.success)
          .having((s) => s.trips.single.routeId, 'trips for', _second.routeId),
    ],
    verify: (bloc) {
      expect(bloc.state.query, _second);
      expect(bloc.state.trips.single.routeId, _second.routeId);
    },
  );

  blocTest<TripsBloc, TripsState>(
    'an older response arriving first is ignored too',
    build: () => TripsBloc(GetTrips(repository)),
    act: (bloc) async {
      bloc.add(TripsRequested(_first));
      await Future<void>.delayed(Duration.zero);
      bloc.add(TripsRequested(_second));
      await Future<void>.delayed(Duration.zero);

      repository.respond(_first);
      await Future<void>.delayed(Duration.zero);
      repository.respond(_second);
      await Future<void>.delayed(Duration.zero);
    },
    verify: (bloc) {
      expect(bloc.state.query, _second);
      expect(bloc.state.status, TripsStatus.success);
      expect(bloc.state.trips.single.routeId, _second.routeId);
    },
  );
}
