import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tbd_shuttle_mobile/app/app_shell.dart';
import 'package:tbd_shuttle_mobile/app/routes.dart';
import 'package:tbd_shuttle_mobile/core/domain/ids.dart';
import 'package:tbd_shuttle_mobile/core/domain/service_date.dart';
import 'package:tbd_shuttle_mobile/core/presentation/l10n/l10n.dart';
import 'package:tbd_shuttle_mobile/core/presentation/widgets/state_views.dart';
import 'package:tbd_shuttle_mobile/features/booking/booking_dependencies.dart';
import 'package:tbd_shuttle_mobile/features/booking/presentation/bloc/booking_submit_bloc.dart';
import 'package:tbd_shuttle_mobile/features/booking/presentation/screens/booking_screen.dart';
import 'package:tbd_shuttle_mobile/features/booking/presentation/screens/my_bookings_screen.dart';
import 'package:tbd_shuttle_mobile/features/settings/presentation/screens/settings_screen.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/bloc/trip_query.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/screens/trip_search_screen.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/trip_link.dart';

/// Tabs of the bottom navigation bar, in branch order.
abstract final class AppTabs {
  static const find = AppTab(
    key: ValueKey('tab-find'),
    label: _findLabel,
    icon: Icons.directions_bus_outlined,
    selectedIcon: Icons.directions_bus_filled_rounded,
  );
  static const myBookings = AppTab(
    key: ValueKey('tab-bookings'),
    label: _bookingsLabel,
    icon: Icons.confirmation_number_outlined,
    selectedIcon: Icons.confirmation_number_rounded,
  );
  static const settings = AppTab(
    key: ValueKey('tab-settings'),
    label: _settingsLabel,
    icon: Icons.settings_outlined,
    selectedIcon: Icons.settings_rounded,
  );

  static const all = [find, myBookings, settings];

  static String _findLabel(AppLocalizations l10n) => l10n.tabFindBus;
  static String _bookingsLabel(AppLocalizations l10n) => l10n.tabMyBookings;
  static String _settingsLabel(AppLocalizations l10n) => l10n.tabSettings;
}

/// Routes:
/// - a bottom-bar shell with one branch per tab (`/`, `/bookings`,
///   `/settings`);
/// - `/book?…`, the booking form, full screen above the shell.
///
/// Deep links: Android and iOS hand the router the full URI, e.g.
/// `tdbshuttle://trips?route=NLK-PMB&date=2026-12-27`. Its path is empty, which
/// go_router treats as `/`, so `/` reads `route`/`date` from the query.
/// `/trips?route=…&date=…` redirects there.
GoRouter createRouter() {
  final rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');
  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: AppRoutes.home,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) =>
            AppShell(shell: shell, tabs: AppTabs.all),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                name: 'home',
                builder: (context, state) => TripSearchScreen(
                  link: TripLink.fromQuery(state.uri.queryParameters),
                ),
                routes: [
                  GoRoute(
                    path: AppRoutes.bookingPath.substring(1),
                    name: 'booking',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) => _bookingPage(state),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.myBookings,
                name: 'myBookings',
                builder: (context, state) => const MyBookingsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                name: 'settings',
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.trips,
        name: 'trips',
        redirect: (context, state) => Uri(
          path: AppRoutes.home,
          queryParameters: state.uri.queryParameters.isEmpty
              ? null
              : state.uri.queryParameters,
        ).toString(),
      ),
    ],
    // Unknown or malformed links land on a friendly page instead of a crash.
    errorBuilder: (context, state) => const _NotFoundPage(),
  );
}

Widget _bookingPage(GoRouterState state) {
  final params = state.uri.queryParameters;
  final routeId = RouteId.tryParse(params['route']);
  final date = ServiceDate.tryParse(params['date']);
  final tripId = params['trip']?.trim() ?? '';
  if (routeId == null || date == null || tripId.isEmpty) {
    return const _NotFoundPage();
  }
  // A fresh submit bloc per visit: each form starts clean.
  return BlocProvider(
    create: (context) =>
        BookingSubmitBloc(context.read<BookingModule>().createBooking),
    child: BookingScreen(
      query: TripQuery(routeId, date),
      tripId: TripId(tripId),
    ),
  );
}

class _NotFoundPage extends StatelessWidget {
  const _NotFoundPage();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(),
      body: MessageView(
        icon: Icons.link_off_rounded,
        title: l10n.notFoundTitle,
        message: l10n.notFoundMessage,
        actionLabel: l10n.goHome,
        onAction: () => context.go(AppRoutes.home),
      ),
    );
  }
}
