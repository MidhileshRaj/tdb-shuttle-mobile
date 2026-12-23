import 'package:tbd_shuttle_mobile/core/domain/service_date.dart';

/// The days a pilgrim can look at and book: today plus the following 6, IST.
abstract final class BookingWindow {
  static const int days = 7;

  static bool contains(ServiceDate today, ServiceDate date) {
    final offset = today.daysUntil(date);
    return offset >= 0 && offset < days;
  }

  static List<ServiceDate> datesFrom(ServiceDate today) => [
    for (var i = 0; i < days; i++) today.addDays(i),
  ];
}
