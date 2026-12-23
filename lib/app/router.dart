import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tbd_shuttle_mobile/app/routes.dart';
import 'package:tbd_shuttle_mobile/core/domain/ids.dart';
import 'package:tbd_shuttle_mobile/core/domain/service_date.dart';
import 'package:tbd_shuttle_mobile/core/presentation/widgets/state_views.dart';
import 'package:tbd_shuttle_mobile/features/booking/booking_dependencies.dart';
import 'package:tbd_shuttle_mobile/features/booking/presentation/bloc/booking_submit_bloc.dart';
import 'package:tbd_shuttle_mobile/features/booking/presentation/screens/booking_screen.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/bloc/trip_query.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/screens/trip_search_screen.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/trip_link.dart';

/// Deep links: Android and iOS hand the router the full URI, e.g.
/// `tdbshuttle://trips?route=NLK-PMB&date=2026-12-27`. Its path is empty, which
/// go_router treats as `/`, so `/` reads `route`/`date` from the query.
/// `/trips?route=…&date=…` is accepted as well.
GoRouter createRouter() => GoRouter(
  initialLocation: AppRoutes.home,
  routes: [
    GoRoute(
      path: AppRoutes.home,
      name: 'home',
      builder: (context, state) =>
          TripSearchScreen(link: TripLink.fromQuery(state.uri.queryParameters)),
      routes: [
        GoRoute(
          path: AppRoutes.bookingPath.substring(1),
          name: 'booking',
          builder: (context, state) {
            final params = state.uri.queryParameters;
            final routeId = RouteId.tryParse(params['route']);
            final date = ServiceDate.tryParse(params['date']);
            final tripId = params['trip']?.trim() ?? '';
            if (routeId == null || date == null || tripId.isEmpty) {
              return const _NotFoundPage();
            }
            // A fresh submit bloc per visit: each form starts clean.
            return BlocProvider(
              create: (context) => BookingSubmitBloc(
                context.read<BookingModule>().createBooking,
              ),
              child: BookingScreen(
                query: TripQuery(routeId, date),
                tripId: TripId(tripId),
              ),
            );
          },
        ),
      ],
    ),
    GoRoute(
      path: AppRoutes.trips,
      name: 'trips',
      builder: (context, state) =>
          TripSearchScreen(link: TripLink.fromQuery(state.uri.queryParameters)),
    ),
  ],
  // Unknown or malformed links land on a friendly page instead of a crash.
  errorBuilder: (context, state) => const _NotFoundPage(),
);

class _NotFoundPage extends StatelessWidget {
  const _NotFoundPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: MessageView(
        icon: Icons.link_off_rounded,
        title: 'Page not found',
        message: "This link doesn't match anything in the app.",
        actionLabel: 'Go to home',
        onAction: () => context.go(AppRoutes.home),
      ),
    );
  }
}
