import 'package:flutter/widgets.dart';
import 'package:tbd_shuttle_mobile/features/settings/domain/entities/language_preference.dart';

extension LanguagePreferenceLocale on LanguagePreference {
  /// The locale for `MaterialApp.locale`; null follows the phone.
  Locale? get locale => switch (languageCode) {
    null => null,
    final code => Locale(code),
  };
}
