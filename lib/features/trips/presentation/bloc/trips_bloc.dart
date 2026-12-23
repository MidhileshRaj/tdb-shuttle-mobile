import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tbd_shuttle_mobile/core/domain/failures.dart';
import 'package:tbd_shuttle_mobile/core/domain/ids.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/entities/trip.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/usecases/get_trips.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/bloc/trip_query.dart';

// ---------------------------------------------------------------- events ---

sealed class TripsEvent extends Equatable {
  const TripsEvent();

  @override
  List<Object?> get props => const [];
}

/// Show trips for [query] (the selection changed).
final class TripsRequested extends TripsEvent {
  const TripsRequested(this.query);

  final TripQuery query;

  @override
  List<Object?> get props => [query];
}

/// Reload the current query (retry button, pull-to-refresh, or after the
/// server rejected a booking because the numbers changed).
final class TripsRefreshRequested extends TripsEvent {
  const TripsRefreshRequested({this.completer});

  /// Completed when the refresh finishes (success or not), e.g. to stop a
  /// pull-to-refresh spinner. Not part of equality.
  final Completer<void>? completer;
}

/// A booking was confirmed by the server: reflect it at once.
final class TripSeatsBooked extends TripsEvent {
  const TripSeatsBooked(this.tripId, this.seats);

  final TripId tripId;
  final int seats;

  @override
  List<Object?> get props => [tripId, seats];
}

// ----------------------------------------------------------------- state ---

enum TripsStatus { initial, loading, success, failure }

final class TripsState extends Equatable {
  const TripsState({
    this.query,
    this.status = TripsStatus.initial,
    this.trips = const [],
    this.error,
  });

  final TripQuery? query;
  final TripsStatus status;
  final List<Trip> trips;

  /// The domain failure when [status] is [TripsStatus.failure].
  final Object? error;

  TripsState copyWith({
    TripsStatus? status,
    List<Trip>? trips,
    Object? error,
  }) => TripsState(
    query: query,
    status: status ?? this.status,
    trips: trips ?? this.trips,
    error: error,
  );

  @override
  List<Object?> get props => [query, status, trips, error];
}

// ------------------------------------------------------------------ bloc ---

class TripsBloc extends Bloc<TripsEvent, TripsState> {
  TripsBloc(this._getTrips) : super(const TripsState()) {
    // restartable: a new selection cancels the load for the previous one, so
    // a slow response for a selection the pilgrim has left is never emitted.
    on<TripsRequested>(_onRequested, transformer: restartable());
    on<TripsRefreshRequested>(_onRefreshRequested, transformer: restartable());
    on<TripSeatsBooked>(_onSeatsBooked);
  }

  final GetTrips _getTrips;

  Future<void> _onRequested(
    TripsRequested event,
    Emitter<TripsState> emit,
  ) async {
    emit(TripsState(query: event.query, status: TripsStatus.loading));
    try {
      final trips = await _getTrips(event.query.routeId, event.query.date);
      // Second guard, independent of the transformer: only the selection
      // currently shown may receive results.
      if (state.query != event.query) return;
      emit(
        TripsState(
          query: event.query,
          status: TripsStatus.success,
          trips: trips,
        ),
      );
    } on Failure catch (failure) {
      if (state.query != event.query) return;
      emit(
        TripsState(
          query: event.query,
          status: TripsStatus.failure,
          error: failure,
        ),
      );
    }
  }

  /// With data on screen the refresh is silent: the list stays (and so does
  /// any open booking form) and a failed refresh keeps the current numbers.
  Future<void> _onRefreshRequested(
    TripsRefreshRequested event,
    Emitter<TripsState> emit,
  ) async {
    try {
      await _refresh(emit);
    } finally {
      event.completer?.complete();
    }
  }

  Future<void> _refresh(Emitter<TripsState> emit) async {
    final query = state.query;
    if (query == null) return;
    final hasData = state.status == TripsStatus.success;
    if (!hasData) emit(state.copyWith(status: TripsStatus.loading));
    try {
      final trips = await _getTrips(query.routeId, query.date);
      if (state.query == query) {
        emit(state.copyWith(status: TripsStatus.success, trips: trips));
      }
    } on Failure catch (failure) {
      if (state.query == query && !hasData) {
        emit(state.copyWith(status: TripsStatus.failure, error: failure));
      }
    }
  }

  /// The server already accepted the booking, so the local list is updated
  /// immediately; then it is reconciled with the server, because counter
  /// sales may have changed the numbers too.
  Future<void> _onSeatsBooked(
    TripSeatsBooked event,
    Emitter<TripsState> emit,
  ) async {
    if (state.status != TripsStatus.success) return;
    emit(
      state.copyWith(
        trips: [
          for (final trip in state.trips)
            if (trip.id == event.tripId)
              trip.withRemainingSeats(
                trip.remainingSeats > event.seats
                    ? trip.remainingSeats - event.seats
                    : 0,
              )
            else
              trip,
        ],
      ),
    );
    add(const TripsRefreshRequested());
  }
}
