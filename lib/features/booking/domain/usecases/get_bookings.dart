import 'package:tbd_shuttle_mobile/features/booking/domain/entities/booking.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/repositories/booking_repository.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/phone_number.dart';

final class GetBookings {
  const GetBookings(this._repository);

  final BookingRepository _repository;

  /// The pilgrim's bookings, by departure time (earliest first).
  Future<List<Booking>> call(PhoneNumber phone) async {
    final bookings = await _repository.getBookings(phone);
    return bookings.where((b) => b.phone == phone).toList()
      ..sort((a, b) => a.departure.compareTo(b.departure));
  }
}
