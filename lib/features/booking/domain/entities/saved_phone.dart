import 'package:tbd_shuttle_mobile/features/booking/domain/value_objects/phone_number.dart';

/// The pilgrim's mobile number kept on this phone, so the booking form and
/// My bookings can fill it in. There are no accounts: bookings are found by
/// mobile number, and this is the only personal detail the app keeps.
final class SavedPhone {
  const SavedPhone({this.remember = true, this.phone})
    : assert(remember || phone == null, 'A number is kept only if remembered');

  /// Nothing saved yet; remembering is on by default.
  static const SavedPhone initial = SavedPhone();

  /// Whether the pilgrim lets the app keep their number.
  final bool remember;

  /// The last number used to book or look up bookings, if remembered.
  final PhoneNumber? phone;

  /// After the pilgrim books or looks up bookings with [number].
  SavedPhone used(PhoneNumber number) =>
      remember ? SavedPhone(phone: number) : this;

  /// Turning remembering off forgets the number straight away.
  SavedPhone withRemember(bool value) =>
      value ? SavedPhone(phone: phone) : const SavedPhone(remember: false);

  SavedPhone forget() => SavedPhone(remember: remember);

  @override
  bool operator ==(Object other) =>
      other is SavedPhone && other.remember == remember && other.phone == phone;

  @override
  int get hashCode => Object.hash(remember, phone);

  @override
  String toString() => 'SavedPhone(remember: $remember, phone: $phone)';
}
