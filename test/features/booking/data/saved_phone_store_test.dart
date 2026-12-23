import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tbd_shuttle_mobile/features/booking/data/stores/shared_prefs_saved_phone_store.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/entities/saved_phone.dart';
import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/phone_number.dart';

void main() {
  final phone = PhoneNumber('98765 43210');

  group('SavedPhone rules', () {
    test('remembers a used number by default', () {
      expect(SavedPhone.initial.used(phone).phone, phone);
    });

    test('keeps nothing while remembering is off', () {
      const off = SavedPhone(remember: false);
      expect(off.used(phone), off);
    });

    test('turning remembering off forgets the number at once', () {
      final saved = SavedPhone.initial.used(phone);
      expect(saved.withRemember(false), const SavedPhone(remember: false));
      expect(saved.withRemember(true), saved);
    });

    test('forget keeps the choice to remember', () {
      expect(SavedPhone.initial.used(phone).forget(), SavedPhone.initial);
    });
  });

  group('SharedPrefsSavedPhoneStore', () {
    Future<SharedPrefsSavedPhoneStore> store([
      Map<String, Object> values = const {},
    ]) async {
      SharedPreferences.setMockInitialValues(values);
      return SharedPrefsSavedPhoneStore(await SharedPreferences.getInstance());
    }

    test('starts empty, remembering on', () async {
      expect(await (await store()).load(), SavedPhone.initial);
    });

    test('a saved number is read back after a restart', () async {
      final first = await store();
      await first.save(SavedPhone(phone: phone));

      final again = SharedPrefsSavedPhoneStore(
        await SharedPreferences.getInstance(),
      );
      expect((await again.load()).phone, phone);
    });

    test('turning remembering off removes the number from storage', () async {
      final s = await store();
      await s.save(SavedPhone(phone: phone));
      await s.save(const SavedPhone(remember: false));

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(SharedPrefsSavedPhoneStore.phoneKey), isNull);
      expect(await s.load(), const SavedPhone(remember: false));
    });

    test('a corrupted number is ignored', () async {
      final s = await store({SharedPrefsSavedPhoneStore.phoneKey: 'garbage'});
      expect(await s.load(), SavedPhone.initial);
    });
  });
}
