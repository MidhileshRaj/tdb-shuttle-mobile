import 'package:flutter/material.dart';
import 'package:tbd_shuttle_mobile/core/domain/ids.dart';
import 'package:tbd_shuttle_mobile/core/presentation/l10n/l10n.dart';
import 'package:tbd_shuttle_mobile/core/presentation/theme/app_palette.dart';
import 'package:tbd_shuttle_mobile/core/presentation/widgets/large_text.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/entities/trip.dart';

/// Seats at or below this count are highlighted as "only N left".
const int lowSeatThreshold = 5;

/// One departure in the trip list. Only bookable trips are tappable.
///
/// For screen readers the tile is a single node with a short label ("8:00 PM
/// bus, 10 seats left"), a tap action and input focus, so focus can be
/// returned to it after booking.
class TripTile extends StatelessWidget {
  const TripTile({
    super.key,
    required this.trip,
    required this.now,
    required this.onTap,
    this.focusNode,
  });

  final Trip trip;
  final DateTime now;
  final VoidCallback onTap;

  /// Lets the list move focus back to this bus.
  final FocusNode? focusNode;

  static Key keyFor(TripId id) => ValueKey('trip-${id.value}');

  static String statusLabel(AppLocalizations l10n, Trip trip, DateTime now) =>
      switch (trip.availabilityAt(now)) {
        TripAvailability.departed => l10n.tripDeparted,
        TripAvailability.full => l10n.tripFull,
        TripAvailability.available
            when trip.remainingSeats <= lowSeatThreshold =>
          l10n.tripOnlyLeft(trip.remainingSeats),
        TripAvailability.available => l10n.tripSeatsLeft(trip.remainingSeats),
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final availability = trip.availabilityAt(now);
    final bookable = availability == TripAvailability.available;
    final l10n = context.l10n;
    final time = context.format.time(trip.departure);
    final status = statusLabel(l10n, trip, now);

    final statusColors = StatusColors.of(context);
    final badge = switch (availability) {
      TripAvailability.departed => statusColors.departed,
      TripAvailability.full => statusColors.full,
      TripAvailability.available when trip.remainingSeats <= lowSeatThreshold =>
        statusColors.fewLeft,
      TripAvailability.available => statusColors.available,
    };
    final (badgeBackground, badgeForeground) = (
      badge.background,
      badge.foreground,
    );
    final mutedText = bookable ? scheme.primary : scheme.onSurfaceVariant;

    final Widget timeColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          time,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: mutedText,
            decoration: availability == TripAvailability.departed
                ? TextDecoration.lineThrough
                : null,
          ),
        ),
        Text(
          l10n.istLabel,
          style: theme.textTheme.labelSmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
    final Widget details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: badgeBackground,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            child: Text(
              status,
              style: theme.textTheme.labelLarge?.copyWith(
                color: badgeForeground,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: trip.bookedSeats / trip.capacity,
            minHeight: 6,
            backgroundColor: scheme.surfaceContainerHighest,
            color: badgeForeground.withValues(alpha: 0.7),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.tripSeatsFree(trip.remainingSeats, trip.capacity),
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );

    return MergeSemantics(
      key: keyFor(trip.id),
      child: Semantics(
        button: bookable,
        enabled: bookable,
        label: bookable
            ? l10n.tripTileBookable(time, status)
            : l10n.tripTileUnavailable(time, status),
        child: Card(
          child: InkWell(
            focusNode: focusNode,
            onTap: bookable ? onTap : null,
            // The label above says it all; the texts below would repeat it.
            child: ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final chevron = bookable
                        ? Icon(
                            Icons.chevron_right_rounded,
                            color: scheme.primary,
                          )
                        : null;
                    // With large text the time takes too much of the row,
                    // so it goes above the details instead of beside them.
                    if (!fitsSideBySide(
                      context,
                      constraints.maxWidth,
                      baseWidth: 200,
                    )) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(child: timeColumn),
                              ?chevron,
                            ],
                          ),
                          const SizedBox(height: 12),
                          details,
                        ],
                      );
                    }
                    return Row(
                      children: [
                        timeColumn,
                        const SizedBox(width: 16),
                        Expanded(child: details),
                        if (chevron != null) ...[
                          const SizedBox(width: 8),
                          chevron,
                        ],
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
