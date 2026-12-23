import 'package:equatable/equatable.dart';

/// Lifecycle of data loaded from the backend, shared by simple cubits.
///
/// Sealed so screens switch exhaustively over loading / data / error and
/// can't forget a state.
sealed class LoadState<T> extends Equatable {
  const LoadState();

  /// The data, if any has been loaded.
  T? get dataOrNull => switch (this) {
    LoadSuccess<T>(:final data) => data,
    _ => null,
  };

  @override
  List<Object?> get props => const [];
}

final class LoadInitial<T> extends LoadState<T> {
  const LoadInitial();
}

final class LoadInProgress<T> extends LoadState<T> {
  const LoadInProgress();
}

final class LoadSuccess<T> extends LoadState<T> {
  const LoadSuccess(this.data);

  final T data;

  @override
  List<Object?> get props => [data];
}

final class LoadFailure<T> extends LoadState<T> {
  const LoadFailure(this.error);

  /// A domain `Failure` (or unexpected error), rendered by the UI.
  final Object error;

  @override
  List<Object?> get props => [error];
}
