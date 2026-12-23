import 'package:flutter/widgets.dart';
import 'package:tbd_shuttle_mobile/core/presentation/formatters.dart';
import 'package:tbd_shuttle_mobile/core/presentation/l10n/generated/app_localizations.dart';

export 'package:tbd_shuttle_mobile/core/presentation/l10n/generated/app_localizations.dart';

/// Short access to the app's strings and formats in widgets.
extension L10nContext on BuildContext {
  /// The app's strings in the current language.
  AppLocalizations get l10n => AppLocalizations.of(this);

  /// Dates, times and seat counts in the current language (times in IST).
  AppFormat get format => AppFormat(l10n);
}
