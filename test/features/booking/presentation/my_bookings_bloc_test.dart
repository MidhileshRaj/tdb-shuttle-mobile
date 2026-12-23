import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tbd_shuttle_mobile/core/domain/failures.dart';
import 'package:tbd_shuttle_mobile/core/domain/ids.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/entities/booking.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/entities/booking_request.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/repositories/booking_repository.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/usecases/cancel_booking.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/usecases/get_bookings.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/idempotency_key.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/passenger_name.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/phone_number.dart';
import 'package:tbd_shuttle_mobile/features/booking/presentation/bloc/my_bookings_bloc.dart';

final _now = DateTime.utc(2026, 12, 23, 6, 30);
final _phone = PhoneNumber('9876543210');
final _otherPhone = PhoneNumber('9123456789');

Booking _booking(
  String id, {
  Duration fromNow = const Duration(days: 1),
  PhoneNumber? phone,
  BookingStatus status = BookingStatus.confirmed,
}) => Booking(
  id: BookingId(id),
  tripId: TripId('NLK-PMB-$id'),
  routeId: RouteId('NLK-PMB'),
  origin: 'Nilakkal',
  destination: 'Pamba',
  departure: _now.add(fromNow),
  passengerName: PassengerName('Ayyappa Das'),
  phone: phone ?? _phone,
  seats: 3,
  status: status,
  createdAt: _now.subtract(const Duration(days: 2)),
);

final _upcoming = _booking('TDB-1');
final _departed = _booking('TDB-2', fromNow: const Duration(hours: -3));
final _later = _booking('TDB-3', fromNow: const Duration(days: 2));

/// A repository the test drives: lists per number, and cancel answers taken
/// from a queue (a value, a failure, or a completer the test completes).
class _FakeRepository implements BookingRepository {
  final Map<PhoneNumber, Object> lists = {};
  final List<Object> cancelAnswers = [];
  final List<BookingId> cancelCalls = [];

  @override
  Future<List<Booking>> getBookings(PhoneNumber phone) async {
    final answer = lists[phone] ?? const <Booking>[];
    return switch (answer) {
      final Completer<List<Booking>> c => c.future,
      final Failure f => throw f,
      final List<Booking> l => l,
      _ => throw StateError('bad answer'),
    };
  }

  @override
  Future<Booking> cancelBooking(BookingId bookingId) async {
    cancelCalls.add(bookingId);
    final answer = cancelAnswers.removeAt(0);
    return switch (answer) {
      final Completer<Booking> c => c.future,
      final Failure f => throw f,
      final Booking b => b,
      _ => throw StateError('bad answer'),
    };
  }

  @override
  Future<Booking> createBooking(BookingRequest request, IdempotencyKey key) =>
      throw UnimplementedError();
}

void main() {
  late _FakeRepository repo;

  setUp(() {
    repo = _FakeRepository()..lists[_phone] = [_later, _departed, _upcoming];
  });

  MyBookingsBloc build() => MyBookingsBloc(
    getBookings: GetBookings(repo),
    cancelBooking: CancelBooking(repo, () => _now),
    clock: () => _now,
  );

  MyBookingsState loaded(List<Booking> bookings, {CancelOutcome? last}) =>
      MyBookingsState(
        phone: _phone,
        status: MyBookingsStatus.success,
        bookings: bookings,
        lastCancel: last,
      );

  final sorted = [_departed, _upcoming, _later];
  final cancelled = _upcoming.copyWith(status: BookingStatus.cancelled);

  group('loading', () {
    blocTest<MyBookingsBloc, MyBookingsState>(
      'lists the bookings for a number, by departure',
      build: build,
      act: (bloc) => bloc.add(MyBookingsRequested(_phone)),
      expect: () => [
        MyBookingsState(phone: _phone, status: MyBookingsStatus.loading),
        loaded(sorted),
      ],
    );

    blocTest<MyBookingsBloc, MyBookingsState>(
      'a failed load can be retried',
      build: build,
      setUp: () => repo.lists[_phone] = const NetworkFailure(),
      act: (bloc) async {
        bloc.add(MyBookingsRequested(_phone));
        await Future<void>.delayed(Duration.zero);
        repo.lists[_phone] = [_upcoming];
        bloc.add(const MyBookingsRefreshRequested());
      },
      expect: () => [
        MyBookingsState(phone: _phone, status: MyBookingsStatus.loading),
        MyBookingsState(
          phone: _phone,
          status: MyBookingsStatus.failure,
          error: const NetworkFailure(),
        ),
        MyBookingsState(phone: _phone, status: MyBookingsStatus.loading),
        loaded([_upcoming]),
      ],
    );

    blocTest<MyBookingsBloc, MyBookingsState>(
      'a failed refresh keeps the list on screen',
      build: build,
      seed: () => loaded([_upcoming]),
      setUp: () => repo.lists[_phone] = const NetworkFailure(),
      act: (bloc) => bloc.add(const MyBookingsRefreshRequested()),
      expect: () => <MyBookingsState>[],
    );

    test('a slow answer for an earlier number never replaces the newer '
        "number's list", () async {
      final slow = Completer<List<Booking>>();
      repo
        ..lists[_phone] = slow
        ..lists[_otherPhone] = <Booking>[];
      final bloc = build()
        ..add(MyBookingsRequested(_phone))
        ..add(MyBookingsRequested(_otherPhone));
      await Future<void>.delayed(Duration.zero);
      slow.complete(sorted);
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state.phone, _otherPhone);
      expect(bloc.state.bookings, isEmpty);
      expect(bloc.state.status, MyBookingsStatus.success);
      await bloc.close();
    });
  });

  group('cancelling', () {
    test('shows the booking cancelled before the server answers, then keeps '
        "the server's copy", () async {
      final answer = Completer<Booking>();
      repo.cancelAnswers.add(answer);
      final bloc = build();
      bloc.emit(loaded(sorted));

      bloc.add(BookingCancelRequested(_upcoming.id));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.bookings[1], cancelled);
      expect(bloc.state.isCancelling(_upcoming.id), isTrue);
      expect(bloc.state.lastCancel, isNull);

      answer.complete(cancelled);
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.bookings, [_departed, cancelled, _later]);
      expect(bloc.state.cancelling, isEmpty);
      expect(bloc.state.lastCancel?.succeeded, isTrue);
      expect(bloc.state.lastCancel?.booking, cancelled);
      await bloc.close();
    });

    blocTest<MyBookingsBloc, MyBookingsState>(
      'rolls back, with the reason, when the server refuses',
      build: build,
      seed: () => loaded(sorted),
      setUp: () => repo.cancelAnswers.add(const TripDepartedFailure()),
      act: (bloc) => bloc.add(BookingCancelRequested(_upcoming.id)),
      expect: () => [
        loaded([
          _departed,
          cancelled,
          _later,
        ]).copyWith(cancelling: {_upcoming.id}),
        loaded(
          sorted,
          last: CancelOutcome(
            seq: 1,
            booking: _upcoming,
            error: const TripDepartedFailure(),
          ),
        ),
      ],
    );

    test('a retry after a lost answer counts "already cancelled" as done, '
        'so it never shows an error for a cancel that worked', () async {
      repo.cancelAnswers.addAll([
        const NetworkFailure(),
        const BookingAlreadyCancelledFailure(),
      ]);
      final bloc = build();
      bloc.emit(loaded(sorted));

      bloc.add(BookingCancelRequested(_upcoming.id));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.bookings[1], _upcoming, reason: 'rolled back');
      expect(bloc.state.lastCancel?.error, const NetworkFailure());
      expect(bloc.state.lastCancel?.error?.outcomeUnknown, isTrue);

      bloc.add(BookingCancelRequested(_upcoming.id));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.bookings[1], cancelled);
      expect(bloc.state.lastCancel?.succeeded, isTrue);
      expect(repo.cancelCalls, [_upcoming.id, _upcoming.id]);
      await bloc.close();
    });

    blocTest<MyBookingsBloc, MyBookingsState>(
      'a departed booking is refused at once, without asking the server',
      build: build,
      seed: () => loaded(sorted),
      act: (bloc) => bloc.add(BookingCancelRequested(_departed.id)),
      expect: () => [
        loaded(
          sorted,
          last: CancelOutcome(
            seq: 1,
            booking: _departed,
            error: const TripDepartedFailure(),
          ),
        ),
      ],
      verify: (_) => expect(repo.cancelCalls, isEmpty),
    );

    test('a second request while one is in flight is ignored', () async {
      final answer = Completer<Booking>();
      repo.cancelAnswers.add(answer);
      final bloc = build();
      bloc.emit(loaded(sorted));

      bloc
        ..add(BookingCancelRequested(_upcoming.id))
        ..add(BookingCancelRequested(_upcoming.id));
      await Future<void>.delayed(Duration.zero);
      answer.complete(cancelled);
      await Future<void>.delayed(Duration.zero);

      expect(repo.cancelCalls, [_upcoming.id]);
      expect(bloc.state.lastCancel?.seq, 1);
      await bloc.close();
    });

    test(
      'a refresh that lands mid-cancel keeps the booking cancelled',
      () async {
        final answer = Completer<Booking>();
        repo.cancelAnswers.add(answer);
        final bloc = build();
        bloc.emit(loaded(sorted));

        bloc.add(BookingCancelRequested(_upcoming.id));
        await Future<void>.delayed(Duration.zero);
        // The server hasn't applied it yet, so the fresh list says confirmed.
        bloc.add(const MyBookingsRefreshRequested());
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.bookings[1], cancelled);

        answer.complete(cancelled);
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.bookings[1], cancelled);
        await bloc.close();
      },
    );
  });

  group('a booking made in the app', () {
    final made = _booking('TDB-9', fromNow: const Duration(hours: 30));

    blocTest<MyBookingsBloc, MyBookingsState>(
      'is added in departure order for the same number',
      build: build,
      seed: () => loaded(sorted),
      act: (bloc) => bloc.add(MyBookingsBookingAdded(made)),
      expect: () => [
        loaded([_departed, _upcoming, made, _later]),
      ],
    );

    blocTest<MyBookingsBloc, MyBookingsState>(
      'is ignored for another number',
      build: build,
      seed: () => loaded(sorted),
      act: (bloc) => bloc.add(
        MyBookingsBookingAdded(_booking('TDB-9', phone: _otherPhone)),
      ),
      expect: () => <MyBookingsState>[],
    );
  });
}
