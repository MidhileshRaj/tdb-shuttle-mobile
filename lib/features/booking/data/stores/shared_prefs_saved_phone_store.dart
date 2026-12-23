import 'package:shared_preferences/shared_preferences.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/entities/saved_phone.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/repositories/saved_phone_store.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/phone_number.dart';

/// Keeps the number as its 10 digits plus a "remember" flag. The number is
/// re-validated on load, so a corrupted entry is ignored.
final class SharedPrefsSavedPhoneStore implements SavedPhoneStore {
  const SharedPrefsSavedPhoneStore(this._prefs);

  static const String rememberKey = 'saved_phone.remember';
  static const String phoneKey = 'saved_phone.number';

  final SharedPreferences _prefs;

  @override
  Future<SavedPhone> load() async {
    try {
      final remember = _prefs.getBool(rememberKey) ?? true;
      if (!remember) return const SavedPhone(remember: false);
      final raw = _prefs.getString(phoneKey);
      return SavedPhone(
        phone: raw == null ? null : PhoneNumber.tryParse(raw),
      );
    } on Object {
      return SavedPhone.initial;
    }
  }

  @override
  Future<void> save(SavedPhone value) async {
    try {
      await _prefs.setBool(rememberKey, value.remember);
      final phone = value.phone;
      if (phone == null) {
        await _prefs.remove(phoneKey);
      } else {
        await _prefs.setString(phoneKey, phone.value);
      }
    } on Object {
      // Not fatal: the pilgrim types the number again next time.
    }
  }
}

/// In-memory store for tests and as the default when nothing is persisted.
final class InMemorySavedPhoneStore implements SavedPhoneStore {
  InMemorySavedPhoneStore([this.saved = SavedPhone.initial]);

  SavedPhone saved;

  @override
  Future<SavedPhone> load() async => saved;

  @override
  Future<void> save(SavedPhone value) async => saved = value;
}
