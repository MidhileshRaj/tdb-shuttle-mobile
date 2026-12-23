import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tbd_shuttle_mobile/app/app_dependencies.dart';
import 'package:tbd_shuttle_mobile/app/router.dart';
import 'package:tbd_shuttle_mobile/core/domain/clock.dart';
import 'package:tbd_shuttle_mobile/core/presentation/theme/app_theme.dart';
import 'package:tbd_shuttle_mobile/features/booking/booking_dependencies.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/bloc/routes_cubit.dart';
import 'package:tbd_shuttle_mobile/features/trips/trips_dependencies.dart';

/// Root widget: exposes feature modules and app-wide blocs to the tree.
class TdbShuttleApp extends StatefulWidget {
  const TdbShuttleApp({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  State<TdbShuttleApp> createState() => _TdbShuttleAppState();
}

class _TdbShuttleAppState extends State<TdbShuttleApp> {
  late final GoRouter _router = createRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final deps = widget.dependencies;
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<Clock>.value(value: deps.clock),
        RepositoryProvider<TripsModule>.value(value: deps.trips),
        RepositoryProvider<BookingModule>.value(value: deps.booking),
      ],
      child: BlocProvider(
        create: (_) => RoutesCubit(deps.trips.getRoutes)..load(),
        child: MaterialApp.router(
          title: 'TDB Shuttle',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          routerConfig: _router,
        ),
      ),
    );
  }
}
