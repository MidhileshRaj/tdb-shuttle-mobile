import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tbd_shuttle_mobile/app/app_dependencies.dart';
import 'package:tbd_shuttle_mobile/app/router.dart';
import 'package:tbd_shuttle_mobile/core/domain/clock.dart';
import 'package:tbd_shuttle_mobile/core/domain/service_date.dart';
import 'package:tbd_shuttle_mobile/core/presentation/l10n/l10n.dart';
import 'package:tbd_shuttle_mobile/core/presentation/theme/app_theme.dart';
import 'package:tbd_shuttle_mobile/features/booking/booking_dependencies.dart';
import 'package:tbd_shuttle_mobile/features/booking/presentation/bloc/my_bookings_bloc.dart';
import 'package:tbd_shuttle_mobile/features/booking/presentation/bloc/saved_phone_bloc.dart';
import 'package:tbd_shuttle_mobile/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:tbd_shuttle_mobile/features/settings/presentation/language_locale.dart';
import 'package:tbd_shuttle_mobile/features/settings/presentation/theme_mode.dart';
import 'package:tbd_shuttle_mobile/features/settings/settings_dependencies.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/bloc/routes_bloc.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/bloc/trip_search_bloc.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/bloc/trips_bloc.dart';
import 'package:tbd_shuttle_mobile/features/trips/presentation/trip_search_messages.dart';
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
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();
  // Built once: switching theme only flips `themeMode`.
  final ThemeData _light = AppTheme.light();
  final ThemeData _dark = AppTheme.dark();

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
        RepositoryProvider<SettingsModule>.value(value: deps.settings),
      ],
      // App-wide blocs: the selection and trip list are shared by the search
      // screen and the booking screen pushed on top of it, and a deep link
      // may change them at any time. Settings, the saved number and the
      // pilgrim's bookings are read by several tabs.
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => SettingsBloc(
              deps.settings,
              theme: deps.restoredTheme,
              language: deps.restoredLanguage,
            )..add(const SettingsStarted()),
          ),
          BlocProvider(
            create: (_) => SavedPhoneBloc(
              deps.booking.saveSavedPhone,
              initial: deps.restoredPhone,
            ),
          ),
          // App-wide so the tab keeps its list, and a new booking can be
          // added to it from the booking form.
          BlocProvider(
            create: (_) => MyBookingsBloc(
              getBookings: deps.booking.getBookings,
              cancelBooking: deps.booking.cancelBooking,
              clock: deps.clock,
            ),
          ),
          BlocProvider(
            create: (_) =>
                RoutesBloc(deps.trips.getRoutes)..add(const RoutesRequested()),
          ),
          BlocProvider(
            create: (_) => TripSearchBloc(
              today: ServiceDate.ofInstant(deps.clock()),
              initial: deps.restoredSelection,
              saveSelection: deps.trips.saveSelection,
            ),
          ),
          BlocProvider(create: (_) => TripsBloc(deps.trips.getTrips)),
        ],
        child: BlocBuilder<SettingsBloc, SettingsState>(
          buildWhen: (previous, current) =>
              previous.theme != current.theme ||
              previous.language != current.language,
          builder: (context, settings) => MaterialApp.router(
            onGenerateTitle: (context) => context.l10n.appTitle,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            debugShowCheckedModeBanner: false,
            theme: _light,
            darkTheme: _dark,
            themeMode: settings.theme.themeMode,
            // Null follows the phone; gen-l10n falls back to English for
            // languages other than Malayalam.
            locale: settings.language.locale,
            routerConfig: _router,
            scaffoldMessengerKey: _messengerKey,
            // Notices (e.g. "that date has passed") are shown here, above the
            // routes, so they survive the page swap after a deep link.
            builder: (context, child) =>
                BlocListener<TripSearchBloc, TripSearchState>(
                  listenWhen: (previous, current) =>
                      current.noticeSeq != previous.noticeSeq &&
                      current.notice != null,
                  listener: (context, state) {
                    _messengerKey.currentState
                      ?..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: Text(
                            TripSearchMessages.notice(
                              context.l10n,
                              state.notice!,
                            ),
                          ),
                        ),
                      );
                  },
                  child: child ?? const SizedBox.shrink(),
                ),
          ),
        ),
      ),
    );
  }
}
