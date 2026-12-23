import 'package:intl/intl.dart';
import 'package:tbd_shuttle_mobile/core/domain/ist.dart';
import 'package:tbd_shuttle_mobile/core/domain/service_date.dart';

/// Display formatting. All times are shown in IST, whatever the device's
/// time zone, because buses run on Kerala time.
abstract final class AppFormat {
  static final DateFormat _time = DateFormat('h:mm a');
  static final DateFormat _dateShort = DateFormat('EEE, d MMM');
  static final DateFormat _dateLong = DateFormat('EEEE, d MMMM');
  static final DateFormat _chipDate = DateFormat('EEE d MMM');

  /// e.g. `8:00 PM` (IST).
  static String time(DateTime instant) => _time.format(Ist.wallClock(instant));

  /// e.g. `Thu, 24 Dec`.
  static String dateShort(ServiceDate date) =>
      _dateShort.format(date.asCalendarDate);

  /// e.g. `Thursday, 24 December`.
  static String dateLong(ServiceDate date) =>
      _dateLong.format(date.asCalendarDate);

  /// `Today`, `Tomorrow`, or e.g. `Sat 26 Dec`.
  static String dayLabel(ServiceDate date, ServiceDate today) {
    if (date == today) return 'Today';
    if (date == today.addDays(1)) return 'Tomorrow';
    return _chipDate.format(date.asCalendarDate);
  }

  /// `1 seat`, `3 seats`.
  static String seats(int count) => count == 1 ? '1 seat' : '$count seats';
}
