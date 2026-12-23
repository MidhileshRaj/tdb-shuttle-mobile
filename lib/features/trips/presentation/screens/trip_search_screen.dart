import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tbd_shuttle_mobile/app/routes.dart';
import 'package:tbd_shuttle_mobile/core/domain/clock.dart';
import 'package:tbd_shuttle_mobile/core/presentation/bloc/load_state.dart';
import 'package:tbd_shuttle_mobile/core/presentation/formatters.dart';
import 'package:tbd_shuttle_mobile/core/presentation/widgets/state_views.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/entities/shuttle_route.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/bloc/routes_cubit.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/bloc/trip_query.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/bloc/trip_search_cubit.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/bloc/trips_bloc.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/widgets/choice_strip.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/widgets/trip_tile.dart';

/// Pick a route and a date, see that day's departures, tap one to book.
class TripSearchScreen extends StatefulWidget {
  const TripSearchScreen({super.key});

  static Key routeChipKey(ShuttleRoute route) =>
      ValueKey('route-${route.id.value}');

  @override
  State<TripSearchScreen> createState() => _TripSearchScreenState();
}

class _TripSearchScreenState extends State<TripSearchScreen> {
  @override
  void initState() {
    super.initState();
    _syncTrips();
  }

  /// Keeps the trip list in step with the selection: defaults the route to
  /// the first one once routes are known, then requests trips whenever the
  /// (route, date) pair differs from what the trips bloc holds.
  void _syncTrips() {
    final routes = context.read<RoutesCubit>().state.dataOrNull;
    if (routes == null || routes.isEmpty) return;

    final search = context.read<TripSearchCubit>();
    final selected = search.state.routeId;
    if (selected == null || !routes.any((r) => r.id == selected)) {
      search.selectRoute(routes.first.id);
    }

    final query = TripQuery(search.state.routeId!, search.state.date);
    final trips = context.read<TripsBloc>();
    if (trips.state.query != query) trips.add(TripsRequested(query));
  }

  Future<void> _refresh() async {
    final routes = context.read<RoutesCubit>();
    final trips = context.read<TripsBloc>();
    if (routes.state is! LoadSuccess) {
      await routes.load();
      return;
    }
    final done = Completer<void>();
    trips.add(TripsRefreshRequested(completer: done));
    await done.future;
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<RoutesCubit, RoutesState>(
          listener: (context, _) => _syncTrips(),
        ),
        BlocListener<TripSearchCubit, TripSearch>(
          listener: (context, _) => _syncTrips(),
        ),
      ],
      child: Scaffold(
        body: RefreshIndicator(
          onRefresh: _refresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              const SliverAppBar.medium(title: Text('Find a shuttle')),
              const _SectionHeader('Route'),
              const SliverToBoxAdapter(child: _RouteSection()),
              BlocBuilder<RoutesCubit, RoutesState>(
                builder: (context, routesState) {
                  final routes = routesState.dataOrNull;
                  if (routes == null || routes.isEmpty) {
                    return const SliverToBoxAdapter(child: SizedBox.shrink());
                  }
                  return BlocBuilder<TripSearchCubit, TripSearch>(
                    builder: (context, search) {
                      final route =
                          routes
                              .where((r) => r.id == search.routeId)
                              .firstOrNull ??
                          routes.first;
                      return SliverMainAxisGroup(
                        slivers: [
                          const _SectionHeader('Date'),
                          const SliverToBoxAdapter(child: _DateSection()),
                          _SectionHeader(
                            'Departures',
                            subtitle:
                                '${route.origin} → ${route.destination} · '
                                '${AppFormat.dateLong(search.date)} · '
                                'times in IST',
                          ),
                          _TripsSliver(query: TripQuery(route.id, search.date)),
                        ],
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RouteSection extends StatelessWidget {
  const _RouteSection();

  @override
  Widget build(BuildContext context) {
    final routesState = context.watch<RoutesCubit>().state;
    final selectedId = context.select<TripSearchCubit, Object?>(
      (c) => c.state.routeId,
    );
    return switch (routesState) {
      LoadSuccess(:final data) when data.isEmpty => const Padding(
        padding: EdgeInsets.symmetric(horizontal: 20),
        child: Text('No routes are scheduled right now.'),
      ),
      LoadSuccess(:final data) => ChoiceStrip<ShuttleRoute>(
        items: data,
        selected: data.where((r) => r.id == selectedId).firstOrNull,
        keyOf: TripSearchScreen.routeChipKey,
        labelOf: (r) => '${r.origin} → ${r.destination}',
        semanticsLabelOf: (r) => 'Route ${r.origin} to ${r.destination}',
        onSelected: (r) => context.read<TripSearchCubit>().selectRoute(r.id),
      ),
      LoadFailure(:final error) => ErrorView(
        error: error,
        onRetry: () => context.read<RoutesCubit>().load(),
      ),
      LoadInitial() ||
      LoadInProgress() => const LoadingView(label: 'Loading routes'),
    };
  }
}

class _DateSection extends StatelessWidget {
  const _DateSection();

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<TripSearchCubit>();
    return ChoiceStrip(
      items: cubit.selectableDates,
      selected: cubit.state.date,
      keyOf: (d) => ValueKey('date-${d.toIso8601()}'),
      labelOf: (d) => AppFormat.dayLabel(d, cubit.today),
      semanticsLabelOf: AppFormat.dateLong,
      onSelected: cubit.selectDate,
    );
  }
}

class _TripsSliver extends StatelessWidget {
  const _TripsSliver({required this.query});

  final TripQuery query;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TripsBloc>().state;
    final now = context.read<Clock>()();

    Widget fill(Widget child) =>
        SliverFillRemaining(hasScrollBody: false, child: child);

    // The bloc may still hold the previous selection for a frame after the
    // pilgrim changes it: show loading rather than the old trips.
    if (state.query != query) {
      return fill(const LoadingView(label: 'Loading departures'));
    }

    return switch (state.status) {
      TripsStatus.success when state.trips.isEmpty => fill(
        const MessageView(
          icon: Icons.event_busy_outlined,
          title: 'No buses on this day',
          message: 'Try another date or route.',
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
              onTap: () => context.push(AppRoutes.booking(query, trip.id)),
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
      TripsStatus.initial || TripsStatus.loading => fill(
        const LoadingView(label: 'Loading departures'),
      ),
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
