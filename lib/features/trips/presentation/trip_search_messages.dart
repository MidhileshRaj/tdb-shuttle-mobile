import 'package:tbd_shuttle_mobile/features/trips/presentation/bloc/trip_search_bloc.dart';

/// User-facing text for trip search notices.
abstract final class TripSearchMessages {
  static String notice(TripSearchNotice notice) => switch (notice) {
    TripSearchNotice.linkDatePast =>
      "That link's date has passed. Showing today's buses.",
    TripSearchNotice.linkDateTooFar =>
      'Bookings open 7 days ahead. Showing today\'s buses.',
    TripSearchNotice.linkRouteInvalid => "That link's route wasn't recognised.",
    TripSearchNotice.routeUnavailable =>
      "That route isn't running. Showing another route.",
  };
}
