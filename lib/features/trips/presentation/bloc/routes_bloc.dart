import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tbd_shuttle_mobile/core/domain/failures.dart';
import 'package:tbd_shuttle_mobile/core/presentation/bloc/load_state.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/entities/shuttle_route.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/usecases/get_routes.dart';

// ---------------------------------------------------------------- events ---

sealed class RoutesEvent extends Equatable {
  const RoutesEvent();

  @override
  List<Object?> get props => const [];
}

/// Load (or reload) the list of routes: app start, retry, pull-to-refresh.
final class RoutesRequested extends RoutesEvent {
  const RoutesRequested({this.completer});

  /// Completed when the load finishes, e.g. to stop a refresh spinner.
  final Completer<void>? completer;
}

// ----------------------------------------------------------------- state ---

typedef RoutesState = LoadState<List<ShuttleRoute>>;

// ------------------------------------------------------------------ bloc ---

class RoutesBloc extends Bloc<RoutesEvent, RoutesState> {
  RoutesBloc(this._getRoutes) : super(const LoadInitial()) {
    // A new request supersedes one still running.
    on<RoutesRequested>(_onRequested, transformer: restartable());
  }

  final GetRoutes _getRoutes;

  /// Without routes on screen, shows loading and then data or the failure.
  /// With routes on screen (a refresh), keeps them until new ones arrive and
  /// keeps them if the refresh fails.
  Future<void> _onRequested(
    RoutesRequested event,
    Emitter<RoutesState> emit,
  ) async {
    try {
      final hasData = state.dataOrNull != null;
      if (!hasData) emit(const LoadInProgress());
      try {
        emit(LoadSuccess(await _getRoutes()));
      } on Failure catch (failure) {
        if (!hasData) emit(LoadFailure(failure));
      }
    } finally {
      event.completer?.complete();
    }
  }
}
