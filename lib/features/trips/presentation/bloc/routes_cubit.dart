import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tbd_shuttle_mobile/core/domain/failures.dart';
import 'package:tbd_shuttle_mobile/core/presentation/bloc/load_state.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/entities/shuttle_route.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/usecases/get_routes.dart';

typedef RoutesState = LoadState<List<ShuttleRoute>>;

/// Loads the list of shuttle routes. Retries only when asked (user action).
class RoutesCubit extends Cubit<RoutesState> {
  RoutesCubit(this._getRoutes) : super(const LoadInitial());

  final GetRoutes _getRoutes;

  /// Loads routes. A refresh keeps showing current routes until new ones
  /// arrive, and keeps them if the refresh fails.
  Future<void> load() async {
    final current = state.dataOrNull;
    if (state is LoadInProgress) return;
    if (current == null) emit(const LoadInProgress());
    try {
      final routes = await _getRoutes();
      if (!isClosed) emit(LoadSuccess(routes));
    } on Failure catch (failure) {
      if (!isClosed && current == null) emit(LoadFailure(failure));
    }
  }
}
