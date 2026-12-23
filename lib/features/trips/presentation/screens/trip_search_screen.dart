import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tbd_shuttle_mobile/app/routes.dart';
import 'package:tbd_shuttle_mobile/core/domain/clock.dart';
import 'package:tbd_shuttle_mobile/core/domain/ids.dart';
import 'package:tbd_shuttle_mobile/core/presentation/bloc/load_state.dart';
import 'package:tbd_shuttle_mobile/core/presentation/l10n/l10n.dart';
import 'package:tbd_shuttle_mobile/core/presentation/widgets/state_views.dart';
import 'package:tbd_shuttle_mobile/features/settings/presentation/widgets/language_menu_button.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/entities/shuttle_route.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/bloc/routes_bloc.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/bloc/trip_query.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/bloc/trip_search_bloc.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/bloc/trips_bloc.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/trip_link.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/widgets/choice_strip.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/widgets/trip_tile.dart';

/// Pick a route and a date, see that day's departures, tap one to book.
///
/// Data flow (all through bloc events):
/// - `RoutesBloc` loads routes, which are fed into `TripSearchBloc` as
///   `TripSearchRoutesLoaded`;
/// - taps, deep links and system back become `TripSearchBloc` events;
/// - every new selection becomes a `TripsRequested` event for `TripsBloc`.
class TripSearchScreen extends StatefulWidget {
  const TripSearchScreen({super.key, this.link});

  /// Selection carried by the URL that opened this screen, if any.
  final TripLink? link;

  static Key routeChipKey(ShuttleRoute route) =>
      ValueKey('route-${route.id.value}');
  static const Key shareButtonKey = ValueKey('share-selection');

  @override
  State<TripSearchScreen> createState() => _TripSearchScreenState();
}

class _TripSearchScreenState extends State<TripSearchScreen> {
  /// The bus whose booking form was opened last, and the focus that goes
  /// back to it when the form closes.
  TripId? _openedTrip;
  final _openedTripFocus = FocusNode(debugLabel: 'opened trip');

  @override
  void dispose() {
    _openedTripFocus.dispose();
    super.dispose();
  }

  /// Opens the booking form. When it closes, focus goes back to the bus that
  /// was opened (as it would for any page a control opened), and then the
  /// booking result, if any, is shown. In that order, screen readers read
  /// the bus and then the result, instead of the focus change cutting the
  /// result off.
  Future<void> _openBooking(TripQuery query, TripId trip) async {
    setState(() => _openedTrip = trip);
    final result = await context.push<String>(AppRoutes.booking(query, trip));
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _openedTripFocus.requestFocus();
      if (result != null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(result)));
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _openLink(widget.link);
    _feedRoutes(context.read<RoutesBloc>().state);
    _requestTrips(context.read<TripSearchBloc>().state);
  }

  @override
  void didUpdateWidget(TripSearchScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.link != oldWidget.link) _openLink(widget.link);
  }

  void _openLink(TripLink? link) {
    if (link == null) return;
    context.read<TripSearchBloc>().add(
      TripSearchLinkOpened(route: link.route, date: link.date),
    );
    // Drop the query from the URL once applied, so the same link opened again
    // later is a new navigation and is applied again.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.go(AppRoutes.home);
    });
  }

  void _feedRoutes(RoutesState state) {
    final routes = state.dataOrNull;
    if (routes == null) return;
    context.read<TripSearchBloc>().add(
      TripSearchRoutesLoaded([for (final r in routes) r.id]),
    );
  }

  void _requestTrips(TripSearchState search) {
    final query = search.query;
    // Wait for routes so a stale restored or linked route is corrected first.
    if (query == null || search.availableRoutes.isEmpty) return;
    final trips = context.read<TripsBloc>();
    if (trips.state.query != query) trips.add(TripsRequested(query));
  }

  Future<void> _refresh() async {
    final routes = context.read<RoutesBloc>();
    final trips = context.read<TripsBloc>();
    final done = Completer<void>();
    if (routes.state is! LoadSuccess) {
      routes.add(RoutesRequested(completer: done));
    } else {
      trips.add(TripsRefreshRequested(completer: done));
    }
    await done.future;
  }

  Future<void> _copyShareLink(TripQuery query) async {
    final messenger = ScaffoldMessenger.of(context);
    final copied = context.l10n.linkCopied;
    await Clipboard.setData(
      ClipboardData(text: AppRoutes.shareLink(query).toString()),
    );
    messenger.showSnackBar(SnackBar(content: Text(copied)));
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<RoutesBloc, RoutesState>(
          listener: (context, state) => _feedRoutes(state),
        ),
        BlocListener<TripSearchBloc, TripSearchState>(
          listenWhen: (previous, current) =>
              previous.query != current.query ||
              previous.availableRoutes != current.availableRoutes,
          listener: (context, state) => _requestTrips(state),
        ),
      ],
      child: BlocBuilder<TripSearchBloc, TripSearchState>(
        buildWhen: (previous, current) =>
            previous.canGoBack != current.canGoBack ||
            previous.query != current.query,
        builder: (context, search) {
          final query = search.query;
          final l10n = context.l10n;
          // System back steps back through earlier selections first; with
          // none left, back leaves the app as usual.
          return PopScope(
            canPop: !search.canGoBack,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) {
                context.read<TripSearchBloc>().add(
                  const TripSearchBackPressed(),
                );
              }
            },
            child: Scaffold(
              body: RefreshIndicator(
                onRefresh: _refresh,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverAppBar.medium(
                      title: Text(l10n.findShuttleTitle),
                      actions: [
                        if (query != null)
                          IconButton(
                            key: TripSearchScreen.shareButtonKey,
                            tooltip: l10n.shareTooltip,
                            icon: const Icon(Icons.share_outlined),
                            onPressed: () => _copyShareLink(query),
                          ),
                        const LanguageMenuButton(),
                      ],
                    ),
                    _SectionHeader(l10n.sectionRoute),
                    const SliverToBoxAdapter(child: _RouteSection()),
                    if (query != null)
                      _TripsSection(
                        openedTrip: _openedTrip,
                        openedTripFocus: _openedTripFocus,
                        onOpen: _openBooking,
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _RouteSection extends StatelessWidget {
  const _RouteSection();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final routesState = context.watch<RoutesBloc>().state;
    final selectedId = context.select<TripSearchBloc, Object?>(
      (b) => b.state.routeId,
    );
    return switch (routesState) {
      LoadSuccess(:final data) when data.isEmpty => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Text(l10n.noRoutes),
      ),
      LoadSuccess(:final data) => ChoiceStrip<ShuttleRoute>(
        items: data,
        selected: data.where((r) => r.id == selectedId).firstOrNull,
        keyOf: TripSearchScreen.routeChipKey,
        labelOf: (r) => l10n.routeName(r.origin, r.destination),
        semanticsLabelOf: (r) =>
            l10n.routeChipSemantics(r.origin, r.destination),
        onSelected: (r) =>
            context.read<TripSearchBloc>().add(TripSearchRouteSelected(r.id)),
      ),
      LoadFailure(:final error) => ErrorView(
        error: error,
        onRetry: () => context.read<RoutesBloc>().add(const RoutesRequested()),
      ),
      LoadInitial() ||
      LoadInProgress() => LoadingView(label: l10n.loadingRoutes),
    };
  }
}

/// Date strip, heading and departures for the current selection.
class _TripsSection extends StatelessWidget {
  const _TripsSection({
    required this.openedTrip,
    required this.openedTripFocus,
    required this.onOpen,
  });

  final TripId? openedTrip;
  final FocusNode openedTripFocus;
  final void Function(TripQuery query, TripId trip) onOpen;

  @override
  Widget build(BuildContext context) {
    final routes = context.select<RoutesBloc, List<ShuttleRoute>?>(
      (b) => b.state.dataOrNull,
    );
    final search = context.watch<TripSearchBloc>().state;
    final query = search.query;
    if (routes == null || routes.isEmpty || query == null) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }
    final route = routes.where((r) => r.id == query.routeId).firstOrNull;
    if (route == null) {
      // The selection is being corrected to a running route.
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    final l10n = context.l10n;
    final format = context.format;
    return SliverMainAxisGroup(
      slivers: [
        _SectionHeader(l10n.sectionDate),
        SliverToBoxAdapter(
          child: ChoiceStrip(
            items: search.selectableDates,
            selected: search.date,
            keyOf: (d) => ValueKey('date-${d.toIso8601()}'),
            labelOf: (d) => format.dayLabel(d, search.today),
            semanticsLabelOf: format.dateLong,
            onSelected: (d) =>
                context.read<TripSearchBloc>().add(TripSearchDateSelected(d)),
          ),
        ),
        _SectionHeader(
          l10n.sectionDepartures,
          subtitle: l10n.departuresSubtitle(
            l10n.routeName(route.origin, route.destination),
            format.dateLong(search.date),
          ),
        ),
        _TripsSliver(
          query: query,
          openedTrip: openedTrip,
          openedTripFocus: openedTripFocus,
          onOpen: onOpen,
        ),
      ],
    );
  }
}

class _TripsSliver extends StatelessWidget {
  const _TripsSliver({
    required this.query,
    required this.openedTrip,
    required this.openedTripFocus,
    required this.onOpen,
  });

  final TripQuery query;
  final TripId? openedTrip;
  final FocusNode openedTripFocus;
  final void Function(TripQuery query, TripId trip) onOpen;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TripsBloc>().state;
    final now = context.read<Clock>()();
    final l10n = context.l10n;

    Widget fill(Widget child) =>
        SliverFillRemaining(hasScrollBody: false, child: child);

    // Only ever render trips for the selection on screen. Until the trips
    // bloc catches up with a new selection, show loading, never old trips.
    if (state.query != query) {
      return fill(LoadingView(label: l10n.loadingDepartures));
    }

    return switch (state.status) {
      TripsStatus.success when state.trips.isEmpty => fill(
        MessageView(
          icon: Icons.event_busy_outlined,
          title: l10n.noBusesTitle,
          message: l10n.noBusesMessage,
        ),
      ),
      TripsStatus.success => SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        sliver: SliverList.separated(
          itemCount: state.trips.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final trip = state.trips[index];
            return TripTile(
              trip: trip,
              now: now,
              focusNode: trip.id == openedTrip ? openedTripFocus : null,
              onTap: () => onOpen(query, trip.id),
            );
          },
        ),
      ),
      TripsStatus.failure => fill(
        ErrorView(
          error: state.error ?? 'Unknown error',
          onRetry: () =>
              context.read<TripsBloc>().add(const TripsRefreshRequested()),
        ),
      ),
      TripsStatus.initial ||
      TripsStatus.loading => fill(LoadingView(label: l10n.loadingDepartures)),
    };
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title, {this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
      sliver: SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(title, style: theme.textTheme.titleMedium),
            ),
            if (subtitle != null)
              Text(
                subtitle!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
