import 'package:intl/intl.dart';
import 'package:tbd_shuttle_mobile/core/domain/ist.dart';
import 'package:tbd_shuttle_mobile/core/domain/service_date.dart';
import 'package:tbd_shuttle_mobile/core/presentation/l10n/generated/app_localizations.dart';

/// Display formatting in the app's language. All times are shown in IST,
/// whatever the device's time zone, because buses run on Kerala time.
///
/// Get one with `context.format`; formatters are cached per language.
final class AppFormat {
  factory AppFormat(AppLocalizations l10n) =>
      _cache[l10n.localeName] ??= AppFormat._(l10n);

  AppFormat._(this._l10n)
    : _time = DateFormat('h:mm a', _l10n.localeName),
      _dateShort = DateFormat('EEE, d MMM', _l10n.localeName),
      _dateLong = DateFormat('EEEE, d MMMM', _l10n.localeName),
      _chipDate = DateFormat('EEE d MMM', _l10n.localeName);

  static final Map<String, AppFormat> _cache = {};

  final AppLocalizations _l10n;
  final DateFormat _time;
  final DateFormat _dateShort;
  final DateFormat _dateLong;
  final DateFormat _chipDate;

  /// e.g. `8:00 PM` (IST).
  String time(DateTime instant) => _time.format(Ist.wallClock(instant));

  /// e.g. `8:00 PM IST`.
  String timeIst(DateTime instant) => _l10n.timeIst(time(instant));

  /// e.g. `Thu, 24 Dec`.
  String dateShort(ServiceDate date) => _dateShort.format(date.asCalendarDate);

  /// e.g. `Thursday, 24 December`.
  String dateLong(ServiceDate date) => _dateLong.format(date.asCalendarDate);

  /// `Today`, `Tomorrow`, or e.g. `Sat 26 Dec`.
  String dayLabel(ServiceDate date, ServiceDate today) {
    if (date == today) return _l10n.today;
    if (date == today.addDays(1)) return _l10n.tomorrow;
    return _chipDate.format(date.asCalendarDate);
  }

  /// `1 seat`, `3 seats`.
  String seats(int count) => _l10n.seats(count);
}
