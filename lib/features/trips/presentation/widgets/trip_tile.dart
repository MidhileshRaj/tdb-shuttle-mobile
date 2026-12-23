import 'package:flutter/material.dart';
import 'package:tbd_shuttle_mobile/core/domain/ids.dart';
import 'package:tbd_shuttle_mobile/core/presentation/formatters.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/entities/trip.dart';

/// Seats at or below this count are highlighted as "only N left".
const int lowSeatThreshold = 5;

/// One departure in the trip list. Only bookable trips are tappable.
class TripTile extends StatelessWidget {
  const TripTile({
    super.key,
    required this.trip,
    required this.now,
    required this.onTap,
  });

  final Trip trip;
  final DateTime now;
  final VoidCallback onTap;

  static Key keyFor(TripId id) => ValueKey('trip-${id.value}');

  static String statusLabel(Trip trip, DateTime now) =>
      switch (trip.availabilityAt(now)) {
        TripAvailability.departed => 'Departed',
        TripAvailability.full => 'Full',
        TripAvailability.available
            when trip.remainingSeats <= lowSeatThreshold =>
          'Only ${trip.remainingSeats} left',
        TripAvailability.available =>
          '${AppFormat.seats(trip.remainingSeats)} left',
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final availability = trip.availabilityAt(now);
    final bookable = availability == TripAvailability.available;
    final time = AppFormat.time(trip.departure);
    final status = statusLabel(trip, now);

    final (badgeBackground, badgeForeground) = switch (availability) {
      TripAvailability.departed => (
        scheme.surfaceContainerHighest,
        scheme.onSurfaceVariant,
      ),
      TripAvailability.full => (scheme.errorContainer, scheme.onErrorContainer),
      TripAvailability.available when trip.remainingSeats <= lowSeatThreshold =>
        (scheme.tertiaryContainer, scheme.onTertiaryContainer),
      TripAvailability.available => (
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
      ),
    };
    final mutedText = bookable ? scheme.onSurface : scheme.onSurfaceVariant;

    return Semantics(
      key: keyFor(trip.id),
      button: bookable,
      enabled: bookable,
      excludeSemantics: true,
      label:
          '$time bus, $status'
          '${bookable ? '' : ', cannot be booked'}',
      onTap: bookable ? onTap : null,
      child: Card(
        child: InkWell(
          onTap: bookable ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Column(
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
                      'IST',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: badgeBackground,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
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
                        '${trip.remainingSeats} of ${trip.capacity} seats free',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (bookable) ...[
                  const SizedBox(width: 8),
                  Icon(Icons.chevron_right_rounded, color: scheme.primary),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
