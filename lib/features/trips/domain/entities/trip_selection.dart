import 'package:tbd_shuttle_mobile/core/domain/ids.dart';
import 'package:tbd_shuttle_mobile/core/domain/service_date.dart';

/// A route and service date the pilgrim is looking at.
final class TripSelection {
  const TripSelection(this.routeId, this.date);

  final RouteId routeId;
  final ServiceDate date;

  @override
  bool operator ==(Object other) =>
      other is TripSelection && other.routeId == routeId && other.date == date;

  @override
  int get hashCode => Object.hash(routeId, date);

  @override
  String toString() => 'TripSelection($routeId, $date)';
}
