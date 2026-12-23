import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/entities/saved_phone.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/usecases/saved_phone_usecases.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/phone_number.dart';

// ---------------------------------------------------------------- events ---

sealed class SavedPhoneEvent extends Equatable {
  const SavedPhoneEvent();

  @override
  List<Object?> get props => const [];
}

/// The pilgrim booked, or looked up bookings, with [phone].
final class SavedPhoneUsed extends SavedPhoneEvent {
  const SavedPhoneUsed(this.phone);

  final PhoneNumber phone;

  @override
  List<Object?> get props => [phone];
}

final class SavedPhoneRememberChanged extends SavedPhoneEvent {
  const SavedPhoneRememberChanged(this.remember);

  final bool remember;

  @override
  List<Object?> get props => [remember];
}

final class SavedPhoneForgotten extends SavedPhoneEvent {
  const SavedPhoneForgotten();
}

// ------------------------------------------------------------------ bloc ---

/// The pilgrim's number as kept on this phone (state is the domain
/// [SavedPhone]); fills in the booking form and My bookings.
class SavedPhoneBloc extends Bloc<SavedPhoneEvent, SavedPhone> {
  SavedPhoneBloc(this._save, {SavedPhone initial = SavedPhone.initial})
    : super(initial) {
    on<SavedPhoneUsed>((event, emit) => _apply(state.used(event.phone), emit));
    on<SavedPhoneRememberChanged>(
      (event, emit) => _apply(state.withRemember(event.remember), emit),
    );
    on<SavedPhoneForgotten>((event, emit) => _apply(state.forget(), emit));
  }

  final SaveSavedPhone _save;

  Future<void> _apply(SavedPhone next, Emitter<SavedPhone> emit) async {
    if (next == state) return;
    emit(next);
    await _save(next);
  }
}
