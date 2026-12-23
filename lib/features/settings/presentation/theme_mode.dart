import 'package:flutter/material.dart';
import 'package:tbd_shuttle_mobile/features/settings/domain/entities/theme_preference.dart';

extension ThemePreferenceMode on ThemePreference {
  ThemeMode get themeMode => switch (this) {
    ThemePreference.system => ThemeMode.system,
    ThemePreference.light => ThemeMode.light,
    ThemePreference.dark => ThemeMode.dark,
  };
}
