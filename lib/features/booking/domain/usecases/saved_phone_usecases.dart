import 'package:tbd_shuttle_mobile/features/booking/domain/entities/saved_phone.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/repositories/saved_phone_store.dart';

final class LoadSavedPhone {
  const LoadSavedPhone(this._store);

  final SavedPhoneStore _store;

  Future<SavedPhone> call() => _store.load();
}

final class SaveSavedPhone {
  const SaveSavedPhone(this._store);

  final SavedPhoneStore _store;

  Future<void> call(SavedPhone value) => _store.save(value);
}
