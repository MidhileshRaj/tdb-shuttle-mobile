import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tbd_shuttle_mobile/core/domain/failures.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/entities/booking.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/entities/booking_request.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/usecases/create_booking.dart';

// ---------------------------------------------------------------- events ---

sealed class BookingSubmitEvent extends Equatable {
  const BookingSubmitEvent();

  @override
  List<Object?> get props => const [];
}

final class BookingSubmitted extends BookingSubmitEvent {
  const BookingSubmitted(this.request);

  final BookingRequest request;

  @override
  List<Object?> get props => [request];
}

// ----------------------------------------------------------------- state ---

enum BookingSubmitStatus { idle, submitting, success, failure }

final class BookingSubmitState extends Equatable {
  const BookingSubmitState({
    this.status = BookingSubmitStatus.idle,
    this.booking,
    this.error,
  });

  final BookingSubmitStatus status;

  /// The confirmed booking when [status] is success.
  final Booking? booking;

  /// The domain failure when [status] is failure.
  final Failure? error;

  bool get isSubmitting => status == BookingSubmitStatus.submitting;

  @override
  List<Object?> get props => [status, booking, error];
}

// ------------------------------------------------------------------ bloc ---

/// One booking attempt from the booking form. On failure the form keeps its
/// values (they live in the form, not here) and the user can try again.
class BookingSubmitBloc extends Bloc<BookingSubmitEvent, BookingSubmitState> {
  BookingSubmitBloc(this._createBooking) : super(const BookingSubmitState()) {
    on<BookingSubmitted>(_onSubmitted);
  }

  final CreateBooking _createBooking;

  Future<void> _onSubmitted(
    BookingSubmitted event,
    Emitter<BookingSubmitState> emit,
  ) async {
    // A request is already in flight: ignore repeated taps.
    if (state.isSubmitting) return;
    emit(const BookingSubmitState(status: BookingSubmitStatus.submitting));
    try {
      final booking = await _createBooking(event.request);
      emit(
        BookingSubmitState(
          status: BookingSubmitStatus.success,
          booking: booking,
        ),
      );
    } on Failure catch (failure) {
      emit(
        BookingSubmitState(status: BookingSubmitStatus.failure, error: failure),
      );
    }
  }
}
