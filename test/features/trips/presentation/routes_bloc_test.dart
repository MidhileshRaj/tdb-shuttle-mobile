import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tbd_shuttle_mobile/api/mock_shuttle_api.dart';
import 'package:tbd_shuttle_mobile/core/domain/failures.dart';
import 'package:tbd_shuttle_mobile/core/presentation/bloc/load_state.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/entities/shuttle_route.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/bloc/routes_bloc.dart';
import 'package:tbd_shuttle_mobile/features/trips/trips_dependencies.dart';

import '../../../helpers/test_app.dart';

void main() {
  late MockShuttleApi api;

  setUp(() => api = reliableApi());

  RoutesBloc build() =>
      RoutesBloc(TripsModule(api, clock: testClock).getRoutes);

  blocTest<RoutesBloc, RoutesState>(
    'RoutesRequested emits loading, then the routes',
    build: build,
    act: (bloc) => bloc.add(const RoutesRequested()),
    expect: () => [
      const LoadInProgress<List<ShuttleRoute>>(),
      isA<LoadSuccess<List<ShuttleRoute>>>().having(
        (s) => s.data.length,
        'route count',
        greaterThanOrEqualTo(3),
      ),
    ],
  );

  blocTest<RoutesBloc, RoutesState>(
    'a network failure is exposed as a domain failure',
    build: () {
      api.failureRate = 1;
      return build();
    },
    act: (bloc) => bloc.add(const RoutesRequested()),
    expect: () => [
      const LoadInProgress<List<ShuttleRoute>>(),
      isA<LoadFailure<List<ShuttleRoute>>>().having(
        (s) => s.error,
        'error',
        isA<NetworkFailure>(),
      ),
    ],
  );

  blocTest<RoutesBloc, RoutesState>(
    'a failed refresh keeps the routes already shown',
    build: build,
    act: (bloc) async {
      bloc.add(const RoutesRequested());
      await bloc.stream.firstWhere((s) => s is LoadSuccess);
      api.failureRate = 1;
      bloc.add(const RoutesRequested());
    },
    wait: const Duration(milliseconds: 50),
    skip: 2,
    expect: () => <RoutesState>[],
    verify: (bloc) =>
        expect(bloc.state, isA<LoadSuccess<List<ShuttleRoute>>>()),
  );
}
