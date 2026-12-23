import 'package:tbd_shuttle_mobile/api/shuttle_api.dart';
import 'package:tbd_shuttle_mobile/core/domain/clock.dart';
import 'package:tbd_shuttle_mobile/features/booking/data/repositories/booking_repository_impl.dart';
import 'package:tbd_shuttle_mobile/features/booking/data/stores/shared_prefs_saved_phone_store.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/repositories/booking_repository.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/repositories/saved_phone_store.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/usecases/cancel_booking.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/usecases/create_booking.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/usecases/get_bookings.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/usecases/saved_phone_usecases.dart';

/// Composition root of the booking feature: the only place that binds the
/// data implementations to the domain ports.
///
/// Built once per app session: [createBooking] remembers unanswered booking
/// attempts, so it must outlive any single booking screen.
final class BookingModule {
  BookingModule(
    ShuttleApi api,
    Clock clock, {
    SavedPhoneStore? savedPhoneStore,
  }) : this.withRepository(
         BookingRepositoryImpl(api),
         clock,
         savedPhoneStore: savedPhoneStore,
       );

  /// For tests that substitute the repository.
  BookingModule.withRepository(
    BookingRepository repository,
    Clock clock, {
    SavedPhoneStore? savedPhoneStore,
  }) : this._(
         repository,
         clock,
         savedPhoneStore ?? InMemorySavedPhoneStore(),
       );

  BookingModule._(
    BookingRepository repository,
    Clock clock,
    SavedPhoneStore savedPhoneStore,
  ) : createBooking = CreateBooking(repository),
      getBookings = GetBookings(repository),
      cancelBooking = CancelBooking(repository, clock),
      loadSavedPhone = LoadSavedPhone(savedPhoneStore),
      saveSavedPhone = SaveSavedPhone(savedPhoneStore);

  final CreateBooking createBooking;
  final GetBookings getBookings;
  final CancelBooking cancelBooking;
  final LoadSavedPhone loadSavedPhone;
  final SaveSavedPhone saveSavedPhone;
}
