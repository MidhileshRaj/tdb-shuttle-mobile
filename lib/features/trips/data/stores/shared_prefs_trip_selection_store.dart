import 'package:shared_preferences/shared_preferences.dart';
import 'package:tbd_shuttle_mobile/core/domain/ids.dart';
import 'package:tbd_shuttle_mobile/core/domain/service_date.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/entities/trip_selection.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/repositories/trip_selection_store.dart';

/// Stores the selection as two strings (`NLK-PMB`, `2026-12-27`). Values are
/// re-validated on load, so a corrupted or outdated entry is simply ignored.
final class SharedPrefsTripSelectionStore implements TripSelectionStore {
  const SharedPrefsTripSelectionStore(this._prefs);

  static const String routeKey = 'trip_selection.route';
  static const String dateKey = 'trip_selection.date';

  final SharedPreferences _prefs;

  @override
  Future<TripSelection?> load() async {
    try {
      final routeId = RouteId.tryParse(_prefs.getString(routeKey));
      final date = ServiceDate.tryParse(_prefs.getString(dateKey));
      if (routeId == null || date == null) return null;
      return TripSelection(routeId, date);
    } on Object {
      return null;
    }
  }

  @override
  Future<void> save(TripSelection selection) async {
    try {
      await _prefs.setString(routeKey, selection.routeId.value);
      await _prefs.setString(dateKey, selection.date.toIso8601());
    } on Object {
      // Losing the selection only means starting from the default next time.
    }
  }
}

/// In-memory store for tests and as a fallback when storage is unavailable.
final class InMemoryTripSelectionStore implements TripSelectionStore {
  InMemoryTripSelectionStore([this.saved]);

  TripSelection? saved;

  @override
  Future<TripSelection?> load() async => saved;

  @override
  Future<void> save(TripSelection selection) async => saved = selection;
}
