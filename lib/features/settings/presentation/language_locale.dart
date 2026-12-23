import 'package:flutter/widgets.dart';
import 'package:tbd_shuttle_mobile/core/presentation/l10n/l10n.dart';
import 'package:tbd_shuttle_mobile/features/settings/domain/entities/language_preference.dart';

extension LanguagePreferenceLocale on LanguagePreference {
  /// The locale for `MaterialApp.locale`; null follows the phone.
  Locale? get locale => switch (languageCode) {
    null => null,
    final code => Locale(code),
  };

  /// The name shown for this choice. A language's own name is the same in
  /// every language ("English", "മലയാളം"), so it can always be found.
  String label(AppLocalizations l10n) => switch (this) {
    LanguagePreference.system => l10n.languageSystem,
    LanguagePreference.english => l10n.languageEnglish,
    LanguagePreference.malayalam => l10n.languageMalayalam,
  };
}
