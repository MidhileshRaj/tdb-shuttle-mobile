/// Which language the app is shown in.
enum LanguagePreference {
  /// Follow the phone's language: Malayalam on a Malayalam phone, otherwise
  /// English (the default).
  system(null),
  english('en'),
  malayalam('ml');

  const LanguagePreference(this.languageCode);

  /// ISO 639-1 code, or null to follow the phone.
  final String? languageCode;

  /// Parses a stored name; unknown values fall back to [system].
  static LanguagePreference fromName(String? name) =>
      values.where((v) => v.name == name).firstOrNull ?? system;
}
