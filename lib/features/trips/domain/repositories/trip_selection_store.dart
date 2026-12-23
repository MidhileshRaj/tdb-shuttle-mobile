import 'package:tbd_shuttle_mobile/features/trips/domain/entities/trip_selection.dart';

/// Port to on-device storage of the last selection, so it survives the app
/// being closed or killed. Implementations never throw: storage problems
/// must not break browsing.
abstract interface class TripSelectionStore {
  /// The last saved selection, or null if none (or it is unreadable).
  Future<TripSelection?> load();

  Future<void> save(TripSelection selection);
}
