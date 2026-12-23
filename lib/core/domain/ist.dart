/// India Standard Time helpers.
///
/// IST is a fixed UTC+05:30 offset with no daylight saving, so a constant
/// offset is exact and we avoid shipping a full time-zone database.
abstract final class Ist {
  static const Duration offset = Duration(hours: 5, minutes: 30);

  /// Wall-clock IST for [instant]. The result is flagged UTC, but its
  /// `year`/`month`/`day`/`hour`/`minute` fields read as IST. Use it for
  /// formatting and calendar maths only, never as an instant.
  static DateTime wallClock(DateTime instant) => instant.toUtc().add(offset);

  /// The instant (UTC) at which the IST wall clock reads the given values.
  static DateTime toInstant(
    int year,
    int month,
    int day, [
    int hour = 0,
    int minute = 0,
  ]) => DateTime.utc(year, month, day, hour, minute).subtract(offset);
}
