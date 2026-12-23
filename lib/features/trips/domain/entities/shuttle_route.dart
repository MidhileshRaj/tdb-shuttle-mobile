import 'package:tbd_shuttle_mobile/core/domain/ids.dart';

/// A shuttle line between a base camp and the temple (or back).
final class ShuttleRoute {
  const ShuttleRoute({
    required this.id,
    required this.origin,
    required this.destination,
    required this.distanceKm,
    required this.typicalDuration,
  });

  final RouteId id;
  final String origin;
  final String destination;
  final int distanceKm;
  final Duration typicalDuration;

  @override
  bool operator ==(Object other) =>
      other is ShuttleRoute &&
      other.id == id &&
      other.origin == origin &&
      other.destination == destination &&
      other.distanceKm == distanceKm &&
      other.typicalDuration == typicalDuration;

  @override
  int get hashCode =>
      Object.hash(id, origin, destination, distanceKm, typicalDuration);

  @override
  String toString() => 'ShuttleRoute($id: $origin → $destination)';
}
