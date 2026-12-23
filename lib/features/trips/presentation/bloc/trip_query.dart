import 'package:equatable/equatable.dart';
import 'package:tbd_shuttle_mobile/core/domain/ids.dart';
import 'package:tbd_shuttle_mobile/core/domain/service_date.dart';

/// Identifies one trip list: a route on an IST service date.
final class TripQuery extends Equatable {
  const TripQuery(this.routeId, this.date);

  final RouteId routeId;
  final ServiceDate date;

  @override
  List<Object?> get props => [routeId, date];
}
