import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tbd_shuttle_mobile/core/presentation/bloc/load_state.dart';
import 'package:tbd_shuttle_mobile/core/presentation/widgets/state_views.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/entities/shuttle_route.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/bloc/routes_cubit.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Widget fill(Widget child) =>
        SliverFillRemaining(hasScrollBody: false, child: child);

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => context.read<RoutesCubit>().load(),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            const SliverAppBar.medium(title: Text('TDB Shuttle')),
            const SliverToBoxAdapter(child: _Hero()),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
              sliver: SliverToBoxAdapter(
                child: Semantics(
                  header: true,
                  child: Text(
                    'Routes',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ),
            ),
            BlocBuilder<RoutesCubit, RoutesState>(
              builder: (context, state) => switch (state) {
                LoadSuccess(:final data) when data.isEmpty => fill(
                  const MessageView(
                    icon: Icons.directions_bus_outlined,
                    title: 'No routes available',
                    message: 'Shuttle routes will appear here once scheduled.',
                  ),
                ),
                LoadSuccess(:final data) => SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  sliver: SliverList.separated(
                    itemCount: data.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) =>
                        _RouteCard(route: data[index]),
                  ),
                ),
                LoadFailure(:final error) => fill(
                  ErrorView(
                    error: error,
                    onRetry: () => context.read<RoutesCubit>().load(),
                  ),
                ),
                LoadInitial() || LoadInProgress() => fill(
                  const LoadingView(label: 'Loading routes'),
                ),
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [scheme.primary, scheme.tertiary],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Festival pilgrim shuttle',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: scheme.onPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Book seats on buses between the base camps and the temple.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onPrimary.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              ExcludeSemantics(
                child: Icon(
                  Icons.directions_bus_filled_rounded,
                  size: 48,
                  color: scheme.onPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RouteCard extends StatelessWidget {
  const _RouteCard({required this.route});

  final ShuttleRoute route;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final minutes = route.typicalDuration.inMinutes;

    return Semantics(
      container: true,
      label:
          '${route.origin} to ${route.destination}, '
          '${route.distanceKm} kilometres, about $minutes minutes',
      child: ExcludeSemantics(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: scheme.primaryContainer,
                  foregroundColor: scheme.onPrimaryContainer,
                  child: const Icon(Icons.route_rounded),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 6,
                        children: [
                          Text(
                            route.origin,
                            style: theme.textTheme.titleMedium,
                          ),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 18,
                            color: scheme.onSurfaceVariant,
                          ),
                          Text(
                            route.destination,
                            style: theme.textTheme.titleMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${route.distanceKm} km · ~$minutes min',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Chip(
                  label: Text(route.id.value),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
