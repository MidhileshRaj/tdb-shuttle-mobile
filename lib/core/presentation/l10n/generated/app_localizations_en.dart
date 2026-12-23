// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'TDB Shuttle';

  @override
  String get tabFindBus => 'Find a bus';

  @override
  String get tabMyBookings => 'My bookings';

  @override
  String get tabSettings => 'Settings';

  @override
  String get loading => 'Loading';

  @override
  String get somethingWentWrong => 'Something went wrong';

  @override
  String get tryAgain => 'Try again';

  @override
  String get retry => 'Retry';

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get istLabel => 'IST';

  @override
  String timeIst(String time) {
    return '$time IST';
  }

  @override
  String seats(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seats',
      one: '1 seat',
    );
    return '$_temp0';
  }

  @override
  String routeName(String origin, String destination) {
    return '$origin → $destination';
  }

  @override
  String get notFoundTitle => 'Page not found';

  @override
  String get notFoundMessage => 'This link doesn\'t match anything in the app.';

  @override
  String get goHome => 'Go to home';

  @override
  String get failureNetwork =>
      'Couldn\'t reach the server. Check your connection and try again.';

  @override
  String get failureNotFound => 'We couldn\'t find what you were looking for.';

  @override
  String get failureValidation =>
      'Some details are not valid. Please check the form.';

  @override
  String get failureTripDeparted => 'This bus has already departed.';

  @override
  String get failureBusFull => 'This bus is now full.';

  @override
  String failureSeatsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Only $count seats are left on this bus.',
      one: 'Only 1 seat is left on this bus.',
    );
    return '$_temp0';
  }

  @override
  String get failureAlreadyCancelled => 'This booking was already cancelled.';

  @override
  String failureAlreadyPlaced(String seats, String bookingId) {
    return 'Your earlier request for $seats had already gone through (booking ID $bookingId), so nothing was booked twice.';
  }

  @override
  String get failureUnexpected => 'Something went wrong. Please try again.';

  @override
  String get findShuttleTitle => 'Find a shuttle';

  @override
  String get shareTooltip => 'Copy link to these buses';

  @override
  String get linkCopied => 'Link copied. Paste it into WhatsApp.';

  @override
  String get sectionRoute => 'Route';

  @override
  String get sectionDate => 'Date';

  @override
  String get sectionDepartures => 'Departures';

  @override
  String departuresSubtitle(String route, String date) {
    return '$route · $date · times in IST';
  }

  @override
  String get noRoutes => 'No routes are scheduled right now.';

  @override
  String routeChipSemantics(String origin, String destination) {
    return 'Route $origin to $destination';
  }

  @override
  String get loadingRoutes => 'Loading routes';

  @override
  String get loadingDepartures => 'Loading departures';

  @override
  String get noBusesTitle => 'No buses on this day';

  @override
  String get noBusesMessage => 'Try another date or route.';

  @override
  String get noticeLinkDatePast =>
      'That link\'s date has passed. Showing today\'s buses.';

  @override
  String get noticeLinkDateTooFar =>
      'Bookings open 7 days ahead. Showing today\'s buses.';

  @override
  String get noticeLinkRouteInvalid => 'That link\'s route wasn\'t recognised.';

  @override
  String get noticeRouteUnavailable =>
      'That route isn\'t running. Showing another route.';

  @override
  String get tripDeparted => 'Departed';

  @override
  String get tripFull => 'Full';

  @override
  String tripOnlyLeft(int count) {
    return 'Only $count left';
  }

  @override
  String tripSeatsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seats left',
      one: '1 seat left',
    );
    return '$_temp0';
  }

  @override
  String tripSeatsFree(int remaining, int capacity) {
    return '$remaining of $capacity seats free';
  }

  @override
  String tripTileBookable(String time, String status) {
    return '$time bus, $status';
  }

  @override
  String tripTileUnavailable(String time, String status) {
    return '$time bus, $status, cannot be booked';
  }

  @override
  String get bookSeatsTitle => 'Book seats';

  @override
  String get bookingWait =>
      'Confirming your booking. Please wait a moment before going back.';

  @override
  String get loadingBus => 'Loading bus';

  @override
  String get busNotFoundTitle => 'Bus not found';

  @override
  String get busNotFoundMessage =>
      'This departure is no longer listed. Pick another bus.';

  @override
  String bookedMessage(String seats, String time, String bookingId) {
    return 'Booked $seats on the $time bus. Booking ID $bookingId';
  }

  @override
  String errorKept(String message) {
    return '$message Your details are kept.';
  }

  @override
  String errorKeptRetrySafe(String message) {
    return '$message Your details are kept, and trying again won\'t book you twice.';
  }

  @override
  String get busDepartedNotice =>
      'This bus has already departed and can no longer be booked.';

  @override
  String get busFullNotice =>
      'This bus is full. Please choose another departure.';

  @override
  String get pilgrimDetails => 'Pilgrim details';

  @override
  String get fullName => 'Full name';

  @override
  String get mobileNumber => 'Mobile number';

  @override
  String get phoneHelper => 'Used to find your bookings later';

  @override
  String get bookingInProgress => 'Booking…';

  @override
  String bookSeatsButton(String seats) {
    return 'Book $seats';
  }

  @override
  String get nameRequired => 'Enter the pilgrim\'s name';

  @override
  String nameTooShort(int min) {
    return 'Name must be at least $min characters';
  }

  @override
  String nameTooLong(int max) {
    return 'Name must be at most $max characters';
  }

  @override
  String get nameInvalidCharacters =>
      'Use letters, spaces, dots, hyphens or apostrophes only';

  @override
  String get nameInvalid => 'Enter a valid name';

  @override
  String get phoneRequired => 'Enter a mobile number';

  @override
  String get phoneInvalid => 'Enter a valid 10-digit Indian mobile number';

  @override
  String get seatsNoneLeft => 'No seats are left on this bus';

  @override
  String seatsAtMost(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: 'You can book at most $max seats',
      one: 'You can book at most 1 seat',
    );
    return '$_temp0';
  }

  @override
  String get seatsAtLeastOne => 'Choose at least 1 seat';

  @override
  String get seatsLabel => 'Number of seats';

  @override
  String seatsHelper(int max) {
    return 'Up to $max on this bus';
  }

  @override
  String get seatsHelperNone => 'No seats left on this bus';

  @override
  String get fewerSeats => 'Fewer seats';

  @override
  String get moreSeats => 'More seats';

  @override
  String seatsSelected(String seats) {
    return '$seats selected';
  }

  @override
  String summarySeatsLeft(int remaining, int capacity) {
    return '$remaining of $capacity seats left';
  }

  @override
  String get myBookingsTitle => 'My bookings';

  @override
  String get showBookings => 'Show';

  @override
  String get showBookingsSemantics => 'Show bookings';

  @override
  String get findBookingsTitle => 'Find your bookings';

  @override
  String get findBookingsMessage =>
      'Enter the mobile number you booked with. No account needed.';

  @override
  String get loadingBookings => 'Loading your bookings';

  @override
  String noBookingsTitle(String phone) {
    return 'No bookings for $phone';
  }

  @override
  String get noBookingsMessage =>
      'Bookings made with this number will appear here.';

  @override
  String bookingsFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bookings found',
      one: '1 booking found',
      zero: 'No bookings found',
    );
    return '$_temp0';
  }

  @override
  String get upcoming => 'Upcoming';

  @override
  String get past => 'Past';

  @override
  String get statusConfirmed => 'Confirmed';

  @override
  String get statusCancelling => 'Cancelling';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get statusDeparted => 'Departed';

  @override
  String statusSemantics(String status) {
    return 'Status: $status';
  }

  @override
  String bookingWhen(String date, String time) {
    return '$date · $time';
  }

  @override
  String bookingSeatsPassenger(String seats, String name) {
    return '$seats · $name';
  }

  @override
  String bookingIdLabel(String id) {
    return 'Booking ID $id';
  }

  @override
  String cannotCancelDeparted(String time) {
    return 'Can\'t be cancelled: this bus left at $time.';
  }

  @override
  String get cancelBooking => 'Cancel booking';

  @override
  String get cancelling => 'Cancelling…';

  @override
  String cancelBookingSemantics(String id) {
    return 'Cancel booking $id';
  }

  @override
  String get cancelDialogTitle => 'Cancel this booking?';

  @override
  String cancelDialogBody(
    String seats,
    String origin,
    String destination,
    String when,
  ) {
    return '$seats from $origin to $destination, $when.\n\nThe seats will be released for other pilgrims. This cannot be undone.';
  }

  @override
  String get keepBooking => 'Keep booking';

  @override
  String cancelSucceeded(String id, String seats) {
    return 'Booking $id cancelled. $seats released.';
  }

  @override
  String cancelDeparted(String id) {
    return 'Booking $id can\'t be cancelled: the bus has already left.';
  }

  @override
  String cancelAlready(String id) {
    return 'Booking $id was already cancelled.';
  }

  @override
  String cancelUnknown(String id, String message) {
    return 'Couldn\'t confirm that booking $id was cancelled. $message It shows as booked; trying again is safe.';
  }

  @override
  String cancelFailed(String id, String message) {
    return 'Couldn\'t cancel booking $id. $message It\'s still booked.';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get sectionAppearance => 'Appearance';

  @override
  String get themeTitle => 'Theme';

  @override
  String get themeHelp =>
      'Dark saves battery at night; System follows your phone.';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageHelp => 'Dates follow the language too.';

  @override
  String get languageSystem => 'Phone\'s language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageMalayalam => 'മലയാളം';

  @override
  String languageMenuTooltip(String current) {
    return 'Language: $current';
  }

  @override
  String get sectionPhone => 'Your mobile number';

  @override
  String get rememberPhone => 'Remember my mobile number';

  @override
  String get rememberPhoneHelp =>
      'Fills in the booking form and My bookings. Kept only on this phone; turning this off forgets it.';

  @override
  String get savedNumber => 'Saved number';

  @override
  String get forget => 'Forget';

  @override
  String get forgetSemantics => 'Forget saved number';

  @override
  String phoneForgotten(String phone) {
    return '$phone was removed from this phone.';
  }

  @override
  String get sectionPermissions => 'Permissions';

  @override
  String get noPermissionsTitle => 'No permissions needed';

  @override
  String get noPermissionsMessage =>
      'TDB Shuttle doesn\'t ask to use anything on your phone. Booking needs only your name and mobile number, which you type in.';

  @override
  String get permissionLocation => 'Location';

  @override
  String get permissionCamera => 'Camera';

  @override
  String get permissionContacts => 'Contacts';

  @override
  String get permissionNotifications => 'Notifications';

  @override
  String get notUsed => 'Not used';

  @override
  String get openPhoneSettings => 'Open phone settings for this app';

  @override
  String get openPhoneSettingsHelp => 'Review permissions, storage and more';

  @override
  String get systemSettingsFailed =>
      'Couldn\'t open your phone\'s settings. Open them from the phone\'s Settings app instead.';

  @override
  String get sectionAbout => 'About';

  @override
  String get version => 'Version';

  @override
  String get versionUnknown => 'Unknown';

  @override
  String versionLabel(String version, String build) {
    return '$version (build $build)';
  }

  @override
  String get timesTitle => 'Times';

  @override
  String get timesMessage =>
      'All departure times are in IST (India Standard Time), whatever time zone your phone is set to.';

  @override
  String get noAccountTitle => 'No account needed';

  @override
  String get noAccountMessage =>
      'Your bookings are found by the mobile number used to book.';

  @override
  String get licences => 'Open-source licences';
}
