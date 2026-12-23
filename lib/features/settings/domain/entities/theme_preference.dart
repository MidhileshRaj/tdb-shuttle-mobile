/// How the app picks light or dark colours.
enum ThemePreference {
  /// Follow the phone's setting (the default).
  system,
  light,
  dark;

  /// Parses a stored name; unknown values fall back to [system].
  static ThemePreference fromName(String? name) =>
      values.where((v) => v.name == name).firstOrNull ?? system;
}
