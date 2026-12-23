import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tbd_shuttle_mobile/api/dtos.dart';
import 'package:tbd_shuttle_mobile/api/mock_shuttle_api.dart';
import 'package:tbd_shuttle_mobile/core/domain/failures.dart';
import 'package:tbd_shuttle_mobile/core/domain/ids.dart';
import 'package:tbd_shuttle_mobile/core/domain/service_date.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/bloc/trip_query.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/bloc/trips_bloc.dart';
import 'package:tbd_shuttle_mobile/features/trips/trips_dependencies.dart';

import '../../../helpers/test_app.dart';

void main() {
  late MockShuttleApi api;
  final tomorrow = TripQuery(RouteId('NLK-PMB'), ServiceDate(2026, 12, 24));

  setUp(() => api = reliableApi());

  TripsBloc build() => TripsBloc(TripsModule(api, clock: testClock).getTrips);

  int remaining(TripsBloc bloc, TripId id) =>
      bloc.state.trips.firstWhere((t) => t.id == id).remainingSeats;

  blocTest<TripsBloc, TripsState>(
    'TripsRequested emits loading, then that day\'s trips',
    build: build,
    act: (bloc) => bloc.add(TripsRequested(tomorrow)),
    expect: () => [
      TripsState(query: tomorrow, status: TripsStatus.loading),
      isA<TripsState>()
          .having((s) => s.status, 'status', TripsStatus.success)
          .having((s) => s.trips, 'trips', isNotEmpty),
    ],
  );

  blocTest<TripsBloc, TripsState>(
    'a network failure is exposed as a domain failure',
    build: () {
      api.failureRate = 1;
      return build();
    },
    act: (bloc) => bloc.add(TripsRequested(tomorrow)),
    expect: () => [
      TripsState(query: tomorrow, status: TripsStatus.loading),
      isA<TripsState>()
          .having((s) => s.status, 'status', TripsStatus.failure)
          .having((s) => s.error, 'error', isA<NetworkFailure>()),
    ],
  );

  blocTest<TripsBloc, TripsState>(
    'TripSeatsBooked updates remaining seats at once (10 - 3 = 7)',
    build: build,
    act: (bloc) async {
      bloc.add(TripsRequested(tomorrow));
      await bloc.stream.firstWhere((s) => s.status == TripsStatus.success);
      // The server has already accepted the booking.
      await api.createBooking(
        BookingRequestDto(
          idempotencyKey: 'trips-bloc-test',
          tripId: SeedTrips.tenLeft.value,
          passengerName: 'Ravi Kumar',
          phone: '9123456789',
          seats: 3,
        ),
      );
      bloc.add(TripSeatsBooked(SeedTrips.tenLeft, 3));
    },
    skip: 2,
    expect: () => [
      isA<TripsState>().having(
        (s) =>
            s.trips.firstWhere((t) => t.id == SeedTrips.tenLeft).remainingSeats,
        'remaining',
        7,
      ),
    ],
    verify: (bloc) => expect(remaining(bloc, SeedTrips.tenLeft), 7),
  );

  blocTest<TripsBloc, TripsState>(
    'a failed refresh keeps the trips on screen',
    build: build,
    act: (bloc) async {
      bloc.add(TripsRequested(tomorrow));
      await bloc.stream.firstWhere((s) => s.status == TripsStatus.success);
      api.failureRate = 1;
      bloc.add(const TripsRefreshRequested());
    },
    skip: 2,
    expect: () => <TripsState>[],
    verify: (bloc) => expect(bloc.state.status, TripsStatus.success),
  );
}
