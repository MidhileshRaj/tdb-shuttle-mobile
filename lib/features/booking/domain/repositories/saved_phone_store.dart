import 'package:tbd_shuttle_mobile/features/booking/domain/entities/saved_phone.dart';

/// Port to on-device storage of the pilgrim's number. Implementations never
/// throw: losing it only means typing the number again.
abstract interface class SavedPhoneStore {
  Future<SavedPhone> load();

  Future<void> save(SavedPhone value);
}
