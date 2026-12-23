import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tbd_shuttle_mobile/core/domain/ids.dart';
import 'package:tbd_shuttle_mobile/core/domain/service_date.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/entities/booking_window.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/entities/trip_selection.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/usecases/restore_trip_selection.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/bloc/trip_query.dart';

// ---------------------------------------------------------------- events ---

sealed class TripSearchEvent extends Equatable {
  const TripSearchEvent();

  @override
  List<Object?> get props => const [];
}

/// The route list arrived: fill in or correct the selected route.
final class TripSearchRoutesLoaded extends TripSearchEvent {
  const TripSearchRoutesLoaded(this.routeIds);

  final List<RouteId> routeIds;

  @override
  List<Object?> get props => [routeIds];
}

/// The pilgrim tapped a route.
final class TripSearchRouteSelected extends TripSearchEvent {
  const TripSearchRouteSelected(this.routeId);

  final RouteId routeId;

  @override
  List<Object?> get props => [routeId];
}

/// The pilgrim tapped a date.
final class TripSearchDateSelected extends TripSearchEvent {
  const TripSearchDateSelected(this.date);

  final ServiceDate date;

  @override
  List<Object?> get props => [date];
}

/// A deep link such as `tdbshuttle://trips?route=NLK-PMB&date=2026-12-27`.
/// Values are raw (untrusted) strings; the bloc validates them.
final class TripSearchLinkOpened extends TripSearchEvent {
  const TripSearchLinkOpened({this.route, this.date});

  final String? route;
  final String? date;

  @override
  List<Object?> get props => [route, date];
}

/// System back: return to the previous selection.
final class TripSearchBackPressed extends TripSearchEvent {
  const TripSearchBackPressed();
}

// ----------------------------------------------------------------- state ---

/// Something the pilgrim should be told about a link or restored selection.
enum TripSearchNotice {
  linkDatePast,
  linkDateTooFar,
  linkRouteInvalid,
  routeUnavailable,
}

final class TripSearchState extends Equatable {
  const TripSearchState({
    required this.today,
    required this.date,
    this.routeId,
    this.availableRoutes = const [],
    this.history = const [],
    this.notice,
    this.noticeSeq = 0,
  });

  /// Today's IST service date, fixed for the life of the bloc.
  final ServiceDate today;

  /// Null until routes are known (or a route was restored or linked).
  final RouteId? routeId;
  final ServiceDate date;

  /// Route ids from the server; empty until loaded.
  final List<RouteId> availableRoutes;

  /// Earlier selections, oldest first. System back walks this list.
  final List<TripSelection> history;

  /// The latest notice. [noticeSeq] changes every time one is raised, so the
  /// same notice twice in a row is still shown twice.
  final TripSearchNotice? notice;
  final int noticeSeq;

  static const int maxHistory = 20;

  bool get canGoBack => history.isNotEmpty;

  List<ServiceDate> get selectableDates => BookingWindow.datesFrom(today);

  /// The trip list to show, once a route is chosen.
  TripQuery? get query => routeId == null ? null : TripQuery(routeId!, date);

  TripSearchState _copy({
    RouteId? routeId,
    ServiceDate? date,
    List<RouteId>? availableRoutes,
    List<TripSelection>? history,
    TripSearchNotice? notice,
    bool raiseNotice = false,
  }) => TripSearchState(
    today: today,
    routeId: routeId ?? this.routeId,
    date: date ?? this.date,
    availableRoutes: availableRoutes ?? this.availableRoutes,
    history: history ?? this.history,
    notice: raiseNotice ? notice : this.notice,
    noticeSeq: raiseNotice ? noticeSeq + 1 : noticeSeq,
  );

  @override
  List<Object?> get props => [
    today,
    routeId,
    date,
    availableRoutes,
    history,
    notice,
    noticeSeq,
  ];
}

// ------------------------------------------------------------------ bloc ---

/// Owns what the pilgrim is looking at: route, date, back history.
///
/// Every change of route or date is saved, so it survives the app being
/// closed or killed. All handlers are synchronous, so events are applied
/// strictly in the order they were added.
class TripSearchBloc extends Bloc<TripSearchEvent, TripSearchState> {
  TripSearchBloc({
    required ServiceDate today,
    TripSelection? initial,
    SaveTripSelection? saveSelection,
  }) : _saveSelection = saveSelection,
       super(
         TripSearchState(
           today: today,
           routeId: initial?.routeId,
           date: initial != null && BookingWindow.contains(today, initial.date)
               ? initial.date
               : today,
         ),
       ) {
    on<TripSearchRoutesLoaded>(_onRoutesLoaded);
    on<TripSearchRouteSelected>(_onRouteSelected);
    on<TripSearchDateSelected>(_onDateSelected);
    on<TripSearchLinkOpened>(_onLinkOpened);
    on<TripSearchBackPressed>(_onBackPressed);
  }

  final SaveTripSelection? _saveSelection;

  void _onRoutesLoaded(
    TripSearchRoutesLoaded event,
    Emitter<TripSearchState> emit,
  ) {
    final routes = event.routeIds;
    if (routes.isEmpty) {
      emit(state._copy(availableRoutes: routes));
      return;
    }
    final current = state.routeId;
    if (current != null && routes.contains(current)) {
      emit(state._copy(availableRoutes: routes));
      return;
    }
    // No route yet, or the restored/linked route no longer runs: fall back
    // to the first route. This is a correction, not a step to go back to.
    emit(
      state._copy(
        availableRoutes: routes,
        routeId: routes.first,
        notice: TripSearchNotice.routeUnavailable,
        raiseNotice: current != null,
      ),
    );
  }

  void _onRouteSelected(
    TripSearchRouteSelected event,
    Emitter<TripSearchState> emit,
  ) => _select(emit, routeId: event.routeId);

  void _onDateSelected(
    TripSearchDateSelected event,
    Emitter<TripSearchState> emit,
  ) {
    if (!BookingWindow.contains(state.today, event.date)) return;
    _select(emit, date: event.date);
  }

  void _onLinkOpened(
    TripSearchLinkOpened event,
    Emitter<TripSearchState> emit,
  ) {
    TripSearchNotice? notice;

    RouteId? routeId;
    if (event.route != null) {
      routeId = RouteId.tryParse(event.route);
      final known = state.availableRoutes;
      if (routeId == null) {
        notice = TripSearchNotice.linkRouteInvalid;
      } else if (known.isNotEmpty && !known.contains(routeId)) {
        notice = TripSearchNotice.routeUnavailable;
        routeId = null;
      }
    }

    ServiceDate? date;
    if (event.date != null) {
      final parsed = ServiceDate.tryParse(event.date);
      if (parsed == null || parsed.isBefore(state.today)) {
        notice ??= TripSearchNotice.linkDatePast;
        date = state.today;
      } else if (!BookingWindow.contains(state.today, parsed)) {
        notice ??= TripSearchNotice.linkDateTooFar;
        date = state.today;
      } else {
        date = parsed;
      }
    }

    _select(emit, routeId: routeId, date: date, notice: notice);
  }

  void _onBackPressed(
    TripSearchBackPressed event,
    Emitter<TripSearchState> emit,
  ) {
    if (!state.canGoBack) return;
    final previous = state.history.last;
    emit(
      state._copy(
        routeId: previous.routeId,
        date: previous.date,
        history: state.history.sublist(0, state.history.length - 1),
      ),
    );
  }

  /// Moves to a new selection, remembering the current one for back.
  void _select(
    Emitter<TripSearchState> emit, {
    RouteId? routeId,
    ServiceDate? date,
    TripSearchNotice? notice,
  }) {
    final nextRoute = routeId ?? state.routeId;
    final nextDate = date ?? state.date;
    final changed = nextRoute != state.routeId || nextDate != state.date;
    if (!changed && notice == null) return;

    var history = state.history;
    final current = state.routeId;
    if (changed && current != null) {
      history = [...history, TripSelection(current, state.date)];
      if (history.length > TripSearchState.maxHistory) {
        history = history.sublist(history.length - TripSearchState.maxHistory);
      }
    }
    emit(
      state._copy(
        routeId: nextRoute,
        date: nextDate,
        history: history,
        notice: notice,
        raiseNotice: notice != null,
      ),
    );
  }

  @override
  void onChange(Change<TripSearchState> change) {
    super.onChange(change);
    final next = change.nextState.query;
    if (next != null && next != change.currentState.query) {
      unawaited(_saveSelection?.call(TripSelection(next.routeId, next.date)));
    }
  }
}
