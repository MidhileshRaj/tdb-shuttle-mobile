import 'package:tbd_shuttle_mobile/api/shuttle_api.dart';
import 'package:tbd_shuttle_mobile/core/data/api_call_guard.dart';
import 'package:tbd_shuttle_mobile/core/domain/ids.dart';
import 'package:tbd_shuttle_mobile/features/booking/data/mappers/booking_mappers.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/entities/booking.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/entities/booking_request.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/repositories/booking_repository.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/idempotency_key.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/phone_number.dart';

final class BookingRepositoryImpl implements BookingRepository {
  const BookingRepositoryImpl(this._api);

  final ShuttleApi _api;

  @override
  Future<Booking> createBooking(BookingRequest request, IdempotencyKey key) =>
      guardApiCall(
        () async => (await _api.createBooking(request.toDto(key))).toDomain(),
      );

  @override
  Future<List<Booking>> getBookings(PhoneNumber phone) =>
      guardApiCall(() async {
        final dtos = await _api.getBookings(phone.value);
        return [for (final dto in dtos) dto.toDomain()];
      });

  @override
  Future<Booking> cancelBooking(BookingId bookingId) => guardApiCall(
    () async => (await _api.cancelBooking(bookingId.value)).toDomain(),
  );
}
