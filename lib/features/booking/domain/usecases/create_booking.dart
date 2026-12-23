import 'package:tbd_shuttle_mobile/features/booking/domain/entities/booking.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/entities/booking_request.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/repositories/booking_repository.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/idempotency_key.dart';

final class CreateBooking {
  const CreateBooking(this._repository);

  final BookingRepository _repository;

  Future<Booking> call(BookingRequest request) =>
      _repository.createBooking(request, IdempotencyKey.generate());
}
