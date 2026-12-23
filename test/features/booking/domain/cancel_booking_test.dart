import 'package:flutter_test/flutter_test.dart';
import 'package:tbd_shuttle_mobile/core/domain/failures.dart';
import 'package:tbd_shuttle_mobile/core/domain/ids.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/entities/booking.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/entities/booking_request.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/repositories/booking_repository.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/usecases/cancel_booking.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/idempotency_key.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/passenger_name.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/phone_number.dart';

final _now = DateTime.utc(2026, 12, 23, 6, 30);

class _RecordingRepository implements BookingRepository {
  final cancelled = <BookingId>[];
  Booking? booking;

  @override
  Future<Booking> cancelBooking(BookingId bookingId) async {
    cancelled.add(bookingId);
    return booking!.copyWith(status: BookingStatus.cancelled);
  }

  @override
  Future<Booking> createBooking(BookingRequest request, IdempotencyKey key) =>
      throw UnimplementedError();

  @override
  Future<List<Booking>> getBookings(PhoneNumber phone) =>
      throw UnimplementedError();
}

Booking _booking({required DateTime departure, BookingStatus? status}) =>
    Booking(
      id: BookingId('TDB-1'),
      tripId: TripId('NLK-PMB-1'),
      routeId: RouteId('NLK-PMB'),
      origin: 'Nilakkal',
      destination: 'Pamba',
      departure: departure,
      passengerName: PassengerName('Ravi Kumar'),
      phone: PhoneNumber('9876543210'),
      seats: 2,
      status: status ?? BookingStatus.confirmed,
      createdAt: _now,
    );

void main() {
  late _RecordingRepository repository;
  late CancelBooking cancel;

  setUp(() {
    repository = _RecordingRepository();
    cancel = CancelBooking(repository, () => _now);
  });

  test('cancels an upcoming booking through the repository', () async {
    final booking = _booking(departure: _now.add(const Duration(hours: 1)));
    repository.booking = booking;

    final result = await cancel(booking);

    expect(result.status, BookingStatus.cancelled);
    expect(repository.cancelled, [booking.id]);
  });

  test('refuses departed bookings without calling the backend', () async {
    final booking = _booking(departure: _now);
    expect(booking.cancellationBlockerAt(_now), CancellationBlocker.departed);
    await expectLater(cancel(booking), throwsA(isA<TripDepartedFailure>()));
    expect(repository.cancelled, isEmpty);
  });

  test('refuses already cancelled bookings', () async {
    final booking = _booking(
      departure: _now.add(const Duration(days: 1)),
      status: BookingStatus.cancelled,
    );
    await expectLater(
      cancel(booking),
      throwsA(isA<BookingAlreadyCancelledFailure>()),
    );
    expect(repository.cancelled, isEmpty);
  });
}
