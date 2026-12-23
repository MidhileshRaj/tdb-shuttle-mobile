import 'package:tbd_shuttle_mobile/core/domain/ids.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/bloc/trip_query.dart';

/// URL paths of the app. Kept apart from the router configuration so screens
/// can build links without importing each other.
abstract final class AppRoutes {
  static const String home = '/';
  static const String trips = '/trips';
  static const String bookingPath = '/book';
  static const String myBookings = '/bookings';
  static const String settings = '/settings';

  /// Custom URL scheme registered on Android and iOS.
  static const String scheme = 'tdbshuttle';

  /// Shareable link to a selection, e.g.
  /// `tdbshuttle://trips?route=NLK-PMB&date=2026-12-27`.
  static Uri shareLink(TripQuery query) => Uri(
    scheme: scheme,
    host: 'trips',
    queryParameters: {
      'route': query.routeId.value,
      'date': query.date.toIso8601(),
    },
  );

  /// `/book?route=NLK-PMB&date=2026-12-24&trip=<tripId>`. Everything the
  /// booking screen needs is in the URL, so it survives process death and
  /// can be opened directly.
  static String booking(TripQuery query, TripId tripId) => Uri(
    path: bookingPath,
    queryParameters: {
      'route': query.routeId.value,
      'date': query.date.toIso8601(),
      'trip': tripId.value,
    },
  ).toString();
}
