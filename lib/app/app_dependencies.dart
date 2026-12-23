import 'package:shared_preferences/shared_preferences.dart';
import 'package:tbd_shuttle_mobile/api/mock_shuttle_api.dart';
import 'package:tbd_shuttle_mobile/api/shuttle_api.dart';
import 'package:tbd_shuttle_mobile/app/platform/method_channel_system_settings.dart';
import 'package:tbd_shuttle_mobile/core/domain/clock.dart';
import 'package:tbd_shuttle_mobile/features/booking/booking_dependencies.dart';
import 'package:tbd_shuttle_mobile/features/booking/data/stores/shared_prefs_saved_phone_store.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/entities/saved_phone.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/repositories/saved_phone_store.dart';
import 'package:tbd_shuttle_mobile/features/settings/data/package_info_app_info_source.dart';
import 'package:tbd_shuttle_mobile/features/settings/data/shared_prefs_settings_store.dart';
import 'package:tbd_shuttle_mobile/features/settings/domain/entities/language_preference.dart';
import 'package:tbd_shuttle_mobile/features/settings/domain/entities/theme_preference.dart';
import 'package:tbd_shuttle_mobile/features/settings/domain/repositories/settings_ports.dart';
import 'package:tbd_shuttle_mobile/features/settings/settings_dependencies.dart';
import 'package:tbd_shuttle_mobile/features/trips/data/stores/shared_prefs_trip_selection_store.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/entities/trip_selection.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/repositories/trip_selection_store.dart';
import 'package:tbd_shuttle_mobile/features/trips/trips_dependencies.dart';

/// Application composition root: builds the object graph once at startup.
///
/// Swapping the mock for a real HTTP client means passing a different
/// [ShuttleApi] here; domain, blocs and widgets are unaffected.
final class AppDependencies {
  /// Synchronous graph with in-memory stores (tests).
  AppDependencies({
    required ShuttleApi api,
    Clock clock = DateTime.now,
    TripSelection? restoredSelection,
    ThemePreference restoredTheme = ThemePreference.system,
    LanguagePreference restoredLanguage = LanguagePreference.system,
    SavedPhone restoredPhone = SavedPhone.initial,
    SystemSettings? systemSettings,
  }) : this._(
         api: api,
         clock: clock,
         trips: TripsModule(api, clock: clock),
         booking: BookingModule(
           api,
           clock,
           savedPhoneStore: InMemorySavedPhoneStore(restoredPhone),
         ),
         settings: SettingsModule(
           store: InMemorySettingsStore(restoredTheme, restoredLanguage),
           systemSettings: systemSettings,
         ),
         restoredSelection: restoredSelection,
         restoredTheme: restoredTheme,
         restoredLanguage: restoredLanguage,
         restoredPhone: restoredPhone,
       );

  AppDependencies._({
    required this.api,
    required this.clock,
    required this.trips,
    required this.booking,
    required this.settings,
    required this.restoredSelection,
    required this.restoredTheme,
    required this.restoredLanguage,
    required this.restoredPhone,
  });

  /// Builds the graph and restores what was saved last time before the
  /// first frame, so the first screen already shows it (and a deep link
  /// handled at startup still wins over the saved selection).
  static Future<AppDependencies> load({
    required ShuttleApi api,
    required TripSelectionStore selectionStore,
    SavedPhoneStore? savedPhoneStore,
    SettingsStore? settingsStore,
    AppInfoSource? appInfoSource,
    SystemSettings? systemSettings,
    Clock clock = DateTime.now,
  }) async {
    final trips = TripsModule(
      api,
      clock: clock,
      selectionStore: selectionStore,
    );
    final booking = BookingModule(api, clock, savedPhoneStore: savedPhoneStore);
    final settings = SettingsModule(
      store: settingsStore,
      appInfoSource: appInfoSource,
      systemSettings: systemSettings,
    );
    final (selection, theme, language, phone) = await (
      trips.restoreSelection(),
      settings.loadTheme(),
      settings.loadLanguage(),
      booking.loadSavedPhone(),
    ).wait;
    return AppDependencies._(
      api: api,
      clock: clock,
      trips: trips,
      booking: booking,
      settings: settings,
      restoredSelection: selection,
      restoredTheme: theme,
      restoredLanguage: language,
      restoredPhone: phone,
    );
  }

  /// Production wiring: mock backend (latency, 20% of requests and 10% of
  /// responses lost), shared_preferences for what is kept between launches,
  /// and the platform for the app version and system settings.
  static Future<AppDependencies> mock() async {
    final prefs = await SharedPreferences.getInstance();
    return load(
      api: MockShuttleApi(),
      selectionStore: SharedPrefsTripSelectionStore(prefs),
      savedPhoneStore: SharedPrefsSavedPhoneStore(prefs),
      settingsStore: SharedPrefsSettingsStore(prefs),
      appInfoSource: const PackageInfoAppInfoSource(),
      systemSettings: const MethodChannelSystemSettings(),
    );
  }

  final ShuttleApi api;
  final Clock clock;
  final TripsModule trips;
  final BookingModule booking;
  final SettingsModule settings;

  /// The selection saved last time, already moved into the booking window.
  final TripSelection? restoredSelection;
  final ThemePreference restoredTheme;
  final LanguagePreference restoredLanguage;
  final SavedPhone restoredPhone;
}
