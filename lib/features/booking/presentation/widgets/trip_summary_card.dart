import 'package:flutter/material.dart';
import 'package:tbd_shuttle_mobile/core/presentation/l10n/l10n.dart';
import 'package:tbd_shuttle_mobile/core/presentation/theme/app_palette.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/entities/shuttle_route.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/entities/trip.dart';

/// What the pilgrim is booking: route, date, time and seats left.
class TripSummaryCard extends StatelessWidget {
  const TripSummaryCard({
    super.key,
    required this.trip,
    required this.dateLabel,
    this.route,
  });

  final Trip trip;
  final ShuttleRoute? route;
  final String dateLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final routeName = route == null
        ? trip.routeId.value
        : l10n.routeName(route!.origin, route!.destination);
    const onBrand = Colors.white;

    // The ticket-like brand card: maroon, with the time in large type.
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppPalette.maroon, AppPalette.maroonDeep],
        ),
        boxShadow: [
          BoxShadow(
            color: AppPalette.maroonDeep.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.directions_bus_rounded,
                  color: AppPalette.goldLight,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    routeName,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: onBrand,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              l10n.bookingWhen(
                dateLabel,
                context.format.timeIst(trip.departure),
              ),
              style: theme.textTheme.headlineSmall?.copyWith(
                color: onBrand,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            DecoratedBox(
              decoration: const ShapeDecoration(
                color: AppPalette.goldLight,
                shape: StadiumBorder(),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                child: Text(
                  l10n.summarySeatsLeft(trip.remainingSeats, trip.capacity),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: AppPalette.goldDeep,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
