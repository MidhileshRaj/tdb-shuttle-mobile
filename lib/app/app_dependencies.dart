import 'package:tbd_shuttle_mobile/api/mock_shuttle_api.dart';
import 'package:tbd_shuttle_mobile/api/shuttle_api.dart';
import 'package:tbd_shuttle_mobile/core/domain/clock.dart';
import 'package:tbd_shuttle_mobile/features/booking/booking_dependencies.dart';
import 'package:tbd_shuttle_mobile/features/trips/trips_dependencies.dart';

/// Application composition root: builds the object graph once at startup.
///
/// Swapping the mock for a real HTTP client means passing a different
/// [ShuttleApi] here; domain, blocs and widgets are unaffected.
final class AppDependencies {
  AppDependencies({required this.api, this.clock = DateTime.now})
    : trips = TripsModule(api),
      booking = BookingModule(api, clock);

  /// The in-memory backend with realistic latency and 20% failures.
  factory AppDependencies.mock({Clock? clock}) {
    final effectiveClock = clock ?? DateTime.now;
    return AppDependencies(
      api: MockShuttleApi(clock: effectiveClock),
      clock: effectiveClock,
    );
  }

  final ShuttleApi api;
  final Clock clock;
  final TripsModule trips;
  final BookingModule booking;
}
