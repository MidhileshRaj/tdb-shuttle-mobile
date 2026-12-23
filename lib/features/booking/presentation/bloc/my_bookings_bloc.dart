import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tbd_shuttle_mobile/core/domain/clock.dart';
import 'package:tbd_shuttle_mobile/core/domain/failures.dart';
import 'package:tbd_shuttle_mobile/core/domain/ids.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/entities/booking.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/usecases/cancel_booking.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/usecases/get_bookings.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/phone_number.dart';

// ---------------------------------------------------------------- events ---

sealed class MyBookingsEvent extends Equatable {
  const MyBookingsEvent();

  @override
  List<Object?> get props => const [];
}

/// Show the bookings made with [phone].
final class MyBookingsRequested extends MyBookingsEvent {
  const MyBookingsRequested(this.phone);

  final PhoneNumber phone;

  @override
  List<Object?> get props => [phone];
}

/// Reload the current number's bookings (pull to refresh, retry).
final class MyBookingsRefreshRequested extends MyBookingsEvent {
  const MyBookingsRefreshRequested({this.completer});

  /// Completed when the refresh finishes, e.g. to stop a pull-to-refresh
  /// spinner. Not part of equality.
  final Completer<void>? completer;
}

/// The pilgrim asked to cancel the booking [bookingId] (and confirmed).
final class BookingCancelRequested extends MyBookingsEvent {
  const BookingCancelRequested(this.bookingId);

  final BookingId bookingId;

  @override
  List<Object?> get props => [bookingId];
}

/// A booking was just made in the app: list it without a reload.
final class MyBookingsBookingAdded extends MyBookingsEvent {
  const MyBookingsBookingAdded(this.booking);

  final Booking booking;

  @override
  List<Object?> get props => [booking];
}

// ----------------------------------------------------------------- state ---

enum MyBookingsStatus { initial, loading, success, failure }

/// The outcome of one cancellation, for a one-off message.
final class CancelOutcome extends Equatable {
  const CancelOutcome({required this.seq, required this.booking, this.error});

  /// Increases with every outcome, so two equal outcomes in a row (the same
  /// failure twice) are still told apart.
  final int seq;

  /// The booking as it now stands: cancelled on success, as it was before
  /// on failure.
  final Booking booking;

  /// Why it could not be cancelled; null when it was.
  final Failure? error;

  bool get succeeded => error == null;

  @override
  List<Object?> get props => [seq, booking, error];
}

final class MyBookingsState extends Equatable {
  const MyBookingsState({
    this.phone,
    this.status = MyBookingsStatus.initial,
    this.bookings = const [],
    this.cancelling = const {},
    this.error,
    this.lastCancel,
  });

  /// The number whose bookings are shown; null until one is entered.
  final PhoneNumber? phone;
  final MyBookingsStatus status;

  /// By departure, earliest first. A booking being cancelled is already
  /// shown as cancelled (optimistic update).
  final List<Booking> bookings;

  /// Bookings whose cancellation is waiting for the server.
  final Set<BookingId> cancelling;

  /// Why loading failed, when [status] is [MyBookingsStatus.failure].
  final Failure? error;

  final CancelOutcome? lastCancel;

  bool isCancelling(BookingId id) => cancelling.contains(id);

  MyBookingsState copyWith({
    MyBookingsStatus? status,
    List<Booking>? bookings,
    Set<BookingId>? cancelling,
    Failure? error,
    CancelOutcome? lastCancel,
  }) => MyBookingsState(
    phone: phone,
    status: status ?? this.status,
    bookings: bookings ?? this.bookings,
    cancelling: cancelling ?? this.cancelling,
    error: error,
    lastCancel: lastCancel ?? this.lastCancel,
  );

  @override
  List<Object?> get props => [
    phone,
    status,
    bookings,
    cancelling,
    error,
    lastCancel,
  ];
}

// ------------------------------------------------------------------ bloc ---

/// A pilgrim's bookings, found by mobile number (there is no login), and
/// their cancellation.
///
/// Cancelling is optimistic: the booking shows as cancelled at once, and is
/// restored, with the reason, if the server refuses or can't be reached.
class MyBookingsBloc extends Bloc<MyBookingsEvent, MyBookingsState> {
  MyBookingsBloc({
    required GetBookings getBookings,
    required CancelBooking cancelBooking,
    required Clock clock,
  }) : _getBookings = getBookings,
       _cancelBooking = cancelBooking,
       _clock = clock,
       super(const MyBookingsState()) {
    // restartable: a new number (or refresh) drops the answer for the
    // previous one, so an old list never replaces a newer one.
    on<MyBookingsRequested>(_onRequested, transformer: restartable());
    on<MyBookingsRefreshRequested>(_onRefresh, transformer: restartable());
    // Concurrent: each booking is cancelled on its own; [_onCancel] ignores
    // a second request for a booking already being cancelled.
    on<BookingCancelRequested>(_onCancel);
    on<MyBookingsBookingAdded>(_onBookingAdded);
  }

  final GetBookings _getBookings;
  final CancelBooking _cancelBooking;
  final Clock _clock;
  int _cancelSeq = 0;

  Future<void> _onRequested(
    MyBookingsRequested event,
    Emitter<MyBookingsState> emit,
  ) async {
    emit(
      MyBookingsState(
        phone: event.phone,
        status: MyBookingsStatus.loading,
        lastCancel: state.lastCancel,
      ),
    );
    await _load(event.phone, emit, quiet: false);
  }

  Future<void> _onRefresh(
    MyBookingsRefreshRequested event,
    Emitter<MyBookingsState> emit,
  ) async {
    try {
      final phone = state.phone;
      if (phone == null) return;
      final quiet = state.status == MyBookingsStatus.success;
      if (!quiet) emit(state.copyWith(status: MyBookingsStatus.loading));
      await _load(phone, emit, quiet: quiet);
    } finally {
      event.completer?.complete();
    }
  }

  /// With a list on screen ([quiet]), a failed reload keeps it.
  Future<void> _load(
    PhoneNumber phone,
    Emitter<MyBookingsState> emit, {
    required bool quiet,
  }) async {
    try {
      final loaded = await _getBookings(phone);
      if (state.phone != phone) return;
      emit(
        state.copyWith(
          status: MyBookingsStatus.success,
          // A cancellation still in flight stays shown as cancelled, even if
          // this list was read before the server applied it.
          bookings: [
            for (final booking in loaded)
              state.isCancelling(booking.id)
                  ? booking.copyWith(status: BookingStatus.cancelled)
                  : booking,
          ],
        ),
      );
    } on Failure catch (failure) {
      if (state.phone != phone || quiet) return;
      emit(state.copyWith(status: MyBookingsStatus.failure, error: failure));
    }
  }

  Future<void> _onCancel(
    BookingCancelRequested event,
    Emitter<MyBookingsState> emit,
  ) async {
    final original = _find(event.bookingId);
    if (original == null || state.isCancelling(event.bookingId)) return;

    // Rules the app can check itself (already cancelled, bus left) fail at
    // once, without touching the list.
    final blocker = original.cancellationBlockerAt(_clock());
    if (blocker != null) {
      emit(
        state.copyWith(
          lastCancel: _outcome(original, switch (blocker) {
            CancellationBlocker.alreadyCancelled =>
              const BookingAlreadyCancelledFailure(),
            CancellationBlocker.departed => const TripDepartedFailure(),
          }),
        ),
      );
      return;
    }

    // Optimistic: shown as cancelled before the server answers.
    emit(
      state.copyWith(
        bookings: _replace(original.copyWith(status: BookingStatus.cancelled)),
        cancelling: {...state.cancelling, original.id},
      ),
    );

    Booking result;
    Failure? error;
    try {
      result = await _cancelBooking(original);
    } on BookingAlreadyCancelledFailure {
      // An earlier attempt reached the server but its answer was lost (or it
      // was cancelled elsewhere): the booking is cancelled, which is what the
      // pilgrim asked for.
      result = original.copyWith(status: BookingStatus.cancelled);
    } on Failure catch (failure) {
      // Roll back: still booked, as far as the app can tell.
      result = original;
      error = failure;
    }

    final stillListed = _find(original.id) != null;
    emit(
      state.copyWith(
        bookings: stillListed ? _replace(result) : null,
        cancelling: {...state.cancelling}..remove(original.id),
        lastCancel: _outcome(result, error),
      ),
    );
  }

  void _onBookingAdded(
    MyBookingsBookingAdded event,
    Emitter<MyBookingsState> emit,
  ) {
    final booking = event.booking;
    if (state.status != MyBookingsStatus.success ||
        state.phone != booking.phone ||
        _find(booking.id) != null) {
      return;
    }
    emit(
      state.copyWith(
        bookings: [...state.bookings, booking]
          ..sort((a, b) => a.departure.compareTo(b.departure)),
      ),
    );
  }

  Booking? _find(BookingId id) =>
      state.bookings.where((b) => b.id == id).firstOrNull;

  List<Booking> _replace(Booking updated) => [
    for (final booking in state.bookings)
      booking.id == updated.id ? updated : booking,
  ];

  CancelOutcome _outcome(Booking booking, Failure? error) =>
      CancelOutcome(seq: ++_cancelSeq, booking: booking, error: error);
}
