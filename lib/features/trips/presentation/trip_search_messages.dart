import 'package:tbd_shuttle_mobile/core/presentation/l10n/l10n.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/bloc/trip_search_bloc.dart';

/// User-facing text for trip search notices.
abstract final class TripSearchMessages {
  static String notice(AppLocalizations l10n, TripSearchNotice notice) =>
      switch (notice) {
        TripSearchNotice.linkDatePast => l10n.noticeLinkDatePast,
        TripSearchNotice.linkDateTooFar => l10n.noticeLinkDateTooFar,
        TripSearchNotice.linkRouteInvalid => l10n.noticeLinkRouteInvalid,
        TripSearchNotice.routeUnavailable => l10n.noticeRouteUnavailable,
      };
}
