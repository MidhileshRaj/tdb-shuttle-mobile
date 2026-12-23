import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tbd_shuttle_mobile/features/settings/domain/entities/app_info.dart';
import 'package:tbd_shuttle_mobile/features/settings/domain/entities/language_preference.dart';
import 'package:tbd_shuttle_mobile/features/settings/domain/entities/theme_preference.dart';
import 'package:tbd_shuttle_mobile/features/settings/settings_dependencies.dart';

// ---------------------------------------------------------------- events ---

sealed class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object?> get props => const [];
}

/// Loads what is only known at run time (the installed version).
final class SettingsStarted extends SettingsEvent {
  const SettingsStarted();
}

final class ThemePreferenceChanged extends SettingsEvent {
  const ThemePreferenceChanged(this.theme);

  final ThemePreference theme;

  @override
  List<Object?> get props => [theme];
}

final class LanguagePreferenceChanged extends SettingsEvent {
  const LanguagePreferenceChanged(this.language);

  final LanguagePreference language;

  @override
  List<Object?> get props => [language];
}

/// The pilgrim wants to review the app's permissions in phone settings.
final class SystemSettingsRequested extends SettingsEvent {
  const SystemSettingsRequested();
}

// ----------------------------------------------------------------- state ---

final class SettingsState extends Equatable {
  const SettingsState({
    this.theme = ThemePreference.system,
    this.language = LanguagePreference.system,
    this.appInfo,
    this.systemSettingsFailures = 0,
  });

  final ThemePreference theme;
  final LanguagePreference language;

  /// Null until loaded, or when the platform can't tell.
  final AppInfo? appInfo;

  /// Counts failed attempts to open phone settings, so each one is
  /// announced even if the previous message is still showing.
  final int systemSettingsFailures;

  SettingsState copyWith({
    ThemePreference? theme,
    LanguagePreference? language,
    AppInfo? appInfo,
    int? systemSettingsFailures,
  }) => SettingsState(
    theme: theme ?? this.theme,
    language: language ?? this.language,
    appInfo: appInfo ?? this.appInfo,
    systemSettingsFailures:
        systemSettingsFailures ?? this.systemSettingsFailures,
  );

  @override
  List<Object?> get props => [theme, language, appInfo, systemSettingsFailures];
}

// ------------------------------------------------------------------ bloc ---

/// App-wide preferences. Lives above `MaterialApp`, which reads the theme
/// and the language.
class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc(
    this._module, {
    ThemePreference theme = ThemePreference.system,
    LanguagePreference language = LanguagePreference.system,
  }) : super(SettingsState(theme: theme, language: language)) {
    on<SettingsStarted>(_onStarted);
    on<ThemePreferenceChanged>(_onThemeChanged);
    on<LanguagePreferenceChanged>(_onLanguageChanged);
    on<SystemSettingsRequested>(_onSystemSettingsRequested);
  }

  final SettingsModule _module;

  Future<void> _onStarted(
    SettingsStarted event,
    Emitter<SettingsState> emit,
  ) async {
    final info = await _module.getAppInfo();
    if (info != null) emit(state.copyWith(appInfo: info));
  }

  Future<void> _onThemeChanged(
    ThemePreferenceChanged event,
    Emitter<SettingsState> emit,
  ) async {
    if (event.theme == state.theme) return;
    emit(state.copyWith(theme: event.theme));
    await _module.saveTheme(event.theme);
  }

  Future<void> _onLanguageChanged(
    LanguagePreferenceChanged event,
    Emitter<SettingsState> emit,
  ) async {
    if (event.language == state.language) return;
    emit(state.copyWith(language: event.language));
    await _module.saveLanguage(event.language);
  }

  Future<void> _onSystemSettingsRequested(
    SystemSettingsRequested event,
    Emitter<SettingsState> emit,
  ) async {
    final opened = await _module.openSystemSettings();
    if (!opened) {
      emit(
        state.copyWith(
          systemSettingsFailures: state.systemSettingsFailures + 1,
        ),
      );
    }
  }
}
