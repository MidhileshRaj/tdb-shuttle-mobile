import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tbd_shuttle_mobile/core/domain/ids.dart';
import 'package:tbd_shuttle_mobile/core/domain/service_date.dart';
import 'package:tbd_shuttle_mobile/features/trips/data/stores/shared_prefs_trip_selection_store.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/entities/trip_selection.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/usecases/restore_trip_selection.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/bloc/trip_query.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/bloc/trip_search_bloc.dart';

final _today = ServiceDate(2026, 12, 23);
final _nlk = RouteId('NLK-PMB');
final _cgn = RouteId('CGN-PMB');
final _erm = RouteId('ERM-PMB');
final _routes = [_nlk, RouteId('PMB-NLK'), _erm, _cgn];

void main() {
  late InMemoryTripSelectionStore store;

  setUp(() => store = InMemoryTripSelectionStore());

  TripSearchBloc build({TripSelection? initial}) => TripSearchBloc(
    today: _today,
    initial: initial,
    saveSelection: SaveTripSelection(store),
  );

  TripQuery? queryOf(TripSearchBloc bloc) => bloc.state.query;

  group('selection', () {
    blocTest<TripSearchBloc, TripSearchState>(
      'routes loaded: the first route is chosen, without a back step',
      build: build,
      act: (bloc) => bloc.add(TripSearchRoutesLoaded(_routes)),
      verify: (bloc) {
        expect(queryOf(bloc), TripQuery(_nlk, _today));
        expect(bloc.state.canGoBack, isFalse);
        expect(bloc.state.notice, isNull);
      },
    );

    blocTest<TripSearchBloc, TripSearchState>(
      'dates outside the 7-day window are ignored',
      build: build,
      act: (bloc) => bloc
        ..add(TripSearchRoutesLoaded(_routes))
        ..add(TripSearchDateSelected(_today.addDays(-1)))
        ..add(TripSearchDateSelected(_today.addDays(7))),
      verify: (bloc) => expect(bloc.state.date, _today),
    );

    blocTest<TripSearchBloc, TripSearchState>(
      'every route or date change is saved for the next launch',
      build: build,
      act: (bloc) => bloc
        ..add(TripSearchRoutesLoaded(_routes))
        ..add(TripSearchRouteSelected(_cgn))
        ..add(TripSearchDateSelected(_today.addDays(4))),
      verify: (_) =>
          expect(store.saved, TripSelection(_cgn, _today.addDays(4))),
    );

    test('a restored selection is shown, and a stale date becomes today', () {
      final restored = build(initial: TripSelection(_erm, _today.addDays(2)));
      expect(queryOf(restored), TripQuery(_erm, _today.addDays(2)));

      final stale = build(initial: TripSelection(_erm, _today.addDays(-3)));
      expect(queryOf(stale), TripQuery(_erm, _today));
    });

    blocTest<TripSearchBloc, TripSearchState>(
      'a restored route that no longer runs falls back with a notice',
      build: () => build(initial: TripSelection(RouteId('OLD-PMB'), _today)),
      act: (bloc) => bloc.add(TripSearchRoutesLoaded(_routes)),
      verify: (bloc) {
        expect(bloc.state.routeId, _nlk);
        expect(bloc.state.notice, TripSearchNotice.routeUnavailable);
      },
    );
  });

  group('system back', () {
    blocTest<TripSearchBloc, TripSearchState>(
      'walks back through earlier selections, newest first',
      build: build,
      act: (bloc) => bloc
        ..add(TripSearchRoutesLoaded(_routes))
        ..add(TripSearchRouteSelected(_cgn))
        ..add(TripSearchDateSelected(_today.addDays(2)))
        ..add(const TripSearchBackPressed()),
      verify: (bloc) {
        expect(queryOf(bloc), TripQuery(_cgn, _today));
        expect(bloc.state.canGoBack, isTrue);
      },
    );

    blocTest<TripSearchBloc, TripSearchState>(
      'two backs return to the first selection, then there is nothing left',
      build: build,
      act: (bloc) => bloc
        ..add(TripSearchRoutesLoaded(_routes))
        ..add(TripSearchRouteSelected(_cgn))
        ..add(TripSearchDateSelected(_today.addDays(2)))
        ..add(const TripSearchBackPressed())
        ..add(const TripSearchBackPressed()),
      verify: (bloc) {
        expect(queryOf(bloc), TripQuery(_nlk, _today));
        expect(bloc.state.canGoBack, isFalse);
      },
    );

    blocTest<TripSearchBloc, TripSearchState>(
      'tapping the current selection again adds no back step',
      build: build,
      act: (bloc) => bloc
        ..add(TripSearchRoutesLoaded(_routes))
        ..add(TripSearchRouteSelected(_nlk))
        ..add(TripSearchDateSelected(_today)),
      verify: (bloc) => expect(bloc.state.canGoBack, isFalse),
    );
  });

  group('deep links', () {
    blocTest<TripSearchBloc, TripSearchState>(
      'a valid link selects its route and date; back returns to before',
      build: build,
      act: (bloc) => bloc
        ..add(TripSearchRoutesLoaded(_routes))
        ..add(const TripSearchLinkOpened(route: 'CGN-PMB', date: '2026-12-27')),
      verify: (bloc) {
        expect(queryOf(bloc), TripQuery(_cgn, ServiceDate(2026, 12, 27)));
        expect(bloc.state.notice, isNull);
        expect(bloc.state.history, [TripSelection(_nlk, _today)]);
      },
    );

    blocTest<TripSearchBloc, TripSearchState>(
      'a link opened before routes load is applied, then checked',
      build: build,
      act: (bloc) => bloc
        ..add(const TripSearchLinkOpened(route: 'cgn-pmb', date: '2026-12-27'))
        ..add(TripSearchRoutesLoaded(_routes)),
      verify: (bloc) {
        expect(queryOf(bloc), TripQuery(_cgn, ServiceDate(2026, 12, 27)));
        // Cold start from a link: nothing to go back to.
        expect(bloc.state.canGoBack, isFalse);
      },
    );

    blocTest<TripSearchBloc, TripSearchState>(
      'a past date shows today with a notice',
      build: build,
      act: (bloc) => bloc
        ..add(TripSearchRoutesLoaded(_routes))
        ..add(const TripSearchLinkOpened(route: 'CGN-PMB', date: '2026-12-01')),
      verify: (bloc) {
        expect(queryOf(bloc), TripQuery(_cgn, _today));
        expect(bloc.state.notice, TripSearchNotice.linkDatePast);
      },
    );

    blocTest<TripSearchBloc, TripSearchState>(
      'a date beyond the booking window shows today with a notice',
      build: build,
      act: (bloc) => bloc
        ..add(TripSearchRoutesLoaded(_routes))
        ..add(const TripSearchLinkOpened(date: '2027-01-15')),
      verify: (bloc) {
        expect(queryOf(bloc), TripQuery(_nlk, _today));
        expect(bloc.state.notice, TripSearchNotice.linkDateTooFar);
      },
    );

    blocTest<TripSearchBloc, TripSearchState>(
      'malformed or unknown routes keep the current route with a notice',
      build: build,
      act: (bloc) async {
        bloc
          ..add(TripSearchRoutesLoaded(_routes))
          ..add(
            const TripSearchLinkOpened(route: '../etc', date: '2026-12-25'),
          );
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.notice, TripSearchNotice.linkRouteInvalid);
        expect(queryOf(bloc), TripQuery(_nlk, ServiceDate(2026, 12, 25)));
        bloc.add(const TripSearchLinkOpened(route: 'XYZ-PMB'));
      },
      verify: (bloc) {
        expect(bloc.state.notice, TripSearchNotice.routeUnavailable);
        expect(bloc.state.routeId, _nlk);
      },
    );

    blocTest<TripSearchBloc, TripSearchState>(
      'the same notice raised twice is announced twice',
      build: build,
      act: (bloc) => bloc
        ..add(TripSearchRoutesLoaded(_routes))
        ..add(const TripSearchLinkOpened(date: '2026-01-01'))
        ..add(const TripSearchLinkOpened(date: '2026-01-01')),
      verify: (bloc) => expect(bloc.state.noticeSeq, 2),
    );
  });
}
