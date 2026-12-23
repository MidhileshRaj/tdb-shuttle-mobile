import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tbd_shuttle_mobile/api/mock_shuttle_api.dart';
import 'package:tbd_shuttle_mobile/core/domain/failures.dart';
import 'package:tbd_shuttle_mobile/core/presentation/bloc/load_state.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/entities/shuttle_route.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/bloc/routes_cubit.dart';
import 'package:tbd_shuttle_mobile/features/trips/trips_dependencies.dart';

final _now = DateTime.utc(2026, 12, 23, 6, 30);

void main() {
  late MockShuttleApi api;

  setUp(() => api = MockShuttleApi.reliable(clock: () => _now));

  RoutesCubit build() => RoutesCubit(TripsModule(api).getRoutes);

  blocTest<RoutesCubit, RoutesState>(
    'emits loading then the routes',
    build: build,
    act: (cubit) => cubit.load(),
    expect: () => [
      const LoadInProgress<List<ShuttleRoute>>(),
      isA<LoadSuccess<dynamic>>().having(
        (s) => (s.data as List).length,
        'route count',
        greaterThanOrEqualTo(3),
      ),
    ],
  );

  blocTest<RoutesCubit, RoutesState>(
    'emits a domain failure when the network fails',
    build: () {
      api.failureRate = 1;
      return build();
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      const LoadInProgress<List<ShuttleRoute>>(),
      isA<LoadFailure<dynamic>>().having(
        (s) => s.error,
        'error',
        isA<NetworkFailure>(),
      ),
    ],
  );

  blocTest<RoutesCubit, RoutesState>(
    'a failed refresh keeps the routes already shown',
    build: build,
    act: (cubit) async {
      await cubit.load();
      api.failureRate = 1;
      await cubit.load();
    },
    skip: 2,
    expect: () => <RoutesState>[],
    verify: (cubit) => expect(cubit.state, isA<LoadSuccess<dynamic>>()),
  );
}
