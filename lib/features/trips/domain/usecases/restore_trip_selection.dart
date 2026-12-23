import 'package:tbd_shuttle_mobile/core/domain/clock.dart';
import 'package:tbd_shuttle_mobile/core/domain/service_date.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/entities/booking_window.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/entities/trip_selection.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/repositories/trip_selection_store.dart';

/// The selection to show when the app starts.
///
/// The route is kept. A saved date that has fallen out of the booking window
/// (the app was reopened days later) becomes today, because past days can't
/// be booked.
final class RestoreTripSelection {
  const RestoreTripSelection(this._store, this._clock);

  final TripSelectionStore _store;
  final Clock _clock;

  Future<TripSelection?> call() async {
    final saved = await _store.load();
    if (saved == null) return null;
    final today = ServiceDate.ofInstant(_clock());
    return BookingWindow.contains(today, saved.date)
        ? saved
        : TripSelection(saved.routeId, today);
  }
}

final class SaveTripSelection {
  const SaveTripSelection(this._store);

  final TripSelectionStore _store;

  Future<void> call(TripSelection selection) => _store.save(selection);
}
