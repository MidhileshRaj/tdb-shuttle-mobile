import 'package:tbd_shuttle_mobile/core/domain/ist.dart';

/// A calendar day of shuttle service, always interpreted in IST.
///
/// Trips are grouped by the IST date they depart on, regardless of the
/// device's time zone, so "date" is a value object rather than a [DateTime].
final class ServiceDate implements Comparable<ServiceDate> {
  const ServiceDate._(this.year, this.month, this.day);

  /// Throws [ArgumentError] for impossible dates such as 2026-02-30.
  factory ServiceDate(int year, int month, int day) {
    final normalised = DateTime.utc(year, month, day);
    if (normalised.year != year ||
        normalised.month != month ||
        normalised.day != day) {
      throw ArgumentError('Invalid date: $year-$month-$day');
    }
    return ServiceDate._(year, month, day);
  }

  /// The IST calendar day that contains [instant].
  factory ServiceDate.ofInstant(DateTime instant) {
    final ist = Ist.wallClock(instant);
    return ServiceDate._(ist.year, ist.month, ist.day);
  }

  static final RegExp _isoPattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  /// Parses `yyyy-MM-dd` (as used in deep links). Returns null when invalid.
  static ServiceDate? tryParse(String? input) {
    final match = _isoPattern.firstMatch(input?.trim() ?? '');
    if (match == null) return null;
    try {
      return ServiceDate(
        int.parse(match.group(1)!),
        int.parse(match.group(2)!),
        int.parse(match.group(3)!),
      );
    } on ArgumentError {
      return null;
    }
  }

  final int year;
  final int month;
  final int day;

  ServiceDate addDays(int days) {
    final shifted = DateTime.utc(year, month, day + days);
    return ServiceDate._(shifted.year, shifted.month, shifted.day);
  }

  /// Whole days from this date to [other] (negative if [other] is earlier).
  int daysUntil(ServiceDate other) =>
      other._asUtcMidnight.difference(_asUtcMidnight).inDays;

  /// The instant at which it is [hour]:[minute] IST on this date.
  DateTime atIst(int hour, [int minute = 0]) =>
      Ist.toInstant(year, month, day, hour, minute);

  /// True when [instant] falls on this IST calendar day.
  bool contains(DateTime instant) => ServiceDate.ofInstant(instant) == this;

  /// A UTC-flagged midnight carrying this date's fields, for formatting.
  DateTime get asCalendarDate => _asUtcMidnight;

  DateTime get _asUtcMidnight => DateTime.utc(year, month, day);

  bool isBefore(ServiceDate other) => compareTo(other) < 0;
  bool isAfter(ServiceDate other) => compareTo(other) > 0;

  /// `yyyy-MM-dd`.
  String toIso8601() =>
      '${year.toString().padLeft(4, '0')}-'
      '${month.toString().padLeft(2, '0')}-'
      '${day.toString().padLeft(2, '0')}';

  @override
  int compareTo(ServiceDate other) {
    if (year != other.year) return year.compareTo(other.year);
    if (month != other.month) return month.compareTo(other.month);
    return day.compareTo(other.day);
  }

  @override
  bool operator ==(Object other) =>
      other is ServiceDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => toIso8601();
}
