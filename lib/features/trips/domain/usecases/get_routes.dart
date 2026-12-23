import 'package:tbd_shuttle_mobile/features/trips/domain/entities/shuttle_route.dart';
import 'package:tbd_shuttle_mobile/features/trips/domain/repositories/trip_repository.dart';

final class GetRoutes {
  const GetRoutes(this._repository);

  final TripRepository _repository;

  Future<List<ShuttleRoute>> call() => _repository.getRoutes();
}
