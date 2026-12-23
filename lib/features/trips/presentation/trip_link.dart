import 'package:equatable/equatable.dart';

/// Raw `route`/`date` values from an incoming link. Validated by
/// `TripSearchBloc`, never trusted here.
final class TripLink extends Equatable {
  const TripLink({this.route, this.date});

  final String? route;
  final String? date;

  /// Null when the URL carries no selection at all.
  static TripLink? fromQuery(Map<String, String> query) {
    final route = query['route'];
    final date = query['date'];
    if (route == null && date == null) return null;
    return TripLink(route: route, date: date);
  }

  @override
  List<Object?> get props => [route, date];
}
