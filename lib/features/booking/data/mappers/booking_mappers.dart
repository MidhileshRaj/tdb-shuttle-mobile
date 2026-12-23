import 'package:tbd_shuttle_mobile/api/dtos.dart';
import 'package:tbd_shuttle_mobile/core/domain/ids.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/entities/booking.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/entities/booking_request.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/idempotency_key.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/passenger_name.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/phone_number.dart';

extension BookingDtoMapper on BookingDto {
  Booking toDomain() => Booking(
    id: BookingId(id),
    tripId: TripId(tripId),
    routeId: RouteId(routeId),
    origin: origin,
    destination: destination,
    departure: departureUtc.toUtc(),
    passengerName: PassengerName(passengerName),
    phone: PhoneNumber(phone),
    seats: seats,
    status: switch (status) {
      BookingStatusDto.confirmed => BookingStatus.confirmed,
      BookingStatusDto.cancelled => BookingStatus.cancelled,
    },
    createdAt: createdAtUtc.toUtc(),
  );
}

extension BookingRequestMapper on BookingRequest {
  BookingRequestDto toDto(IdempotencyKey key) => BookingRequestDto(
    idempotencyKey: key.value,
    tripId: tripId.value,
    passengerName: passengerName.value,
    phone: phone.value,
    seats: seats.value,
  );
}
