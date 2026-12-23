import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ml.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ml'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'TDB Shuttle'**
  String get appTitle;

  /// No description provided for @tabFindBus.
  ///
  /// In en, this message translates to:
  /// **'Find a bus'**
  String get tabFindBus;

  /// No description provided for @tabMyBookings.
  ///
  /// In en, this message translates to:
  /// **'My bookings'**
  String get tabMyBookings;

  /// No description provided for @tabSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get tabSettings;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get somethingWentWrong;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @istLabel.
  ///
  /// In en, this message translates to:
  /// **'IST'**
  String get istLabel;

  /// A departure time followed by the time zone, e.g. 9:00 AM IST.
  ///
  /// In en, this message translates to:
  /// **'{time} IST'**
  String timeIst(String time);

  /// No description provided for @seats.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 seat} other{{count} seats}}'**
  String seats(int count);

  /// No description provided for @routeName.
  ///
  /// In en, this message translates to:
  /// **'{origin} → {destination}'**
  String routeName(String origin, String destination);

  /// No description provided for @notFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get notFoundTitle;

  /// No description provided for @notFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'This link doesn\'t match anything in the app.'**
  String get notFoundMessage;

  /// No description provided for @goHome.
  ///
  /// In en, this message translates to:
  /// **'Go to home'**
  String get goHome;

  /// No description provided for @failureNetwork.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the server. Check your connection and try again.'**
  String get failureNetwork;

  /// No description provided for @failureNotFound.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find what you were looking for.'**
  String get failureNotFound;

  /// No description provided for @failureValidation.
  ///
  /// In en, this message translates to:
  /// **'Some details are not valid. Please check the form.'**
  String get failureValidation;

  /// No description provided for @failureTripDeparted.
  ///
  /// In en, this message translates to:
  /// **'This bus has already departed.'**
  String get failureTripDeparted;

  /// No description provided for @failureBusFull.
  ///
  /// In en, this message translates to:
  /// **'This bus is now full.'**
  String get failureBusFull;

  /// No description provided for @failureSeatsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Only 1 seat is left on this bus.} other{Only {count} seats are left on this bus.}}'**
  String failureSeatsLeft(int count);

  /// No description provided for @failureAlreadyCancelled.
  ///
  /// In en, this message translates to:
  /// **'This booking was already cancelled.'**
  String get failureAlreadyCancelled;

  /// seats is already formatted, e.g. '3 seats'.
  ///
  /// In en, this message translates to:
  /// **'Your earlier request for {seats} had already gone through (booking ID {bookingId}), so nothing was booked twice.'**
  String failureAlreadyPlaced(String seats, String bookingId);

  /// No description provided for @failureUnexpected.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get failureUnexpected;

  /// No description provided for @findShuttleTitle.
  ///
  /// In en, this message translates to:
  /// **'Find a shuttle'**
  String get findShuttleTitle;

  /// No description provided for @shareTooltip.
  ///
  /// In en, this message translates to:
  /// **'Copy link to these buses'**
  String get shareTooltip;

  /// No description provided for @linkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied. Paste it into WhatsApp.'**
  String get linkCopied;

  /// No description provided for @sectionRoute.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get sectionRoute;

  /// No description provided for @sectionDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get sectionDate;

  /// No description provided for @sectionDepartures.
  ///
  /// In en, this message translates to:
  /// **'Departures'**
  String get sectionDepartures;

  /// No description provided for @departuresSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{route} · {date} · times in IST'**
  String departuresSubtitle(String route, String date);

  /// No description provided for @noRoutes.
  ///
  /// In en, this message translates to:
  /// **'No routes are scheduled right now.'**
  String get noRoutes;

  /// No description provided for @routeChipSemantics.
  ///
  /// In en, this message translates to:
  /// **'Route {origin} to {destination}'**
  String routeChipSemantics(String origin, String destination);

  /// No description provided for @loadingRoutes.
  ///
  /// In en, this message translates to:
  /// **'Loading routes'**
  String get loadingRoutes;

  /// No description provided for @loadingDepartures.
  ///
  /// In en, this message translates to:
  /// **'Loading departures'**
  String get loadingDepartures;

  /// No description provided for @noBusesTitle.
  ///
  /// In en, this message translates to:
  /// **'No buses on this day'**
  String get noBusesTitle;

  /// No description provided for @noBusesMessage.
  ///
  /// In en, this message translates to:
  /// **'Try another date or route.'**
  String get noBusesMessage;

  /// No description provided for @noticeLinkDatePast.
  ///
  /// In en, this message translates to:
  /// **'That link\'s date has passed. Showing today\'s buses.'**
  String get noticeLinkDatePast;

  /// No description provided for @noticeLinkDateTooFar.
  ///
  /// In en, this message translates to:
  /// **'Bookings open 7 days ahead. Showing today\'s buses.'**
  String get noticeLinkDateTooFar;

  /// No description provided for @noticeLinkRouteInvalid.
  ///
  /// In en, this message translates to:
  /// **'That link\'s route wasn\'t recognised.'**
  String get noticeLinkRouteInvalid;

  /// No description provided for @noticeRouteUnavailable.
  ///
  /// In en, this message translates to:
  /// **'That route isn\'t running. Showing another route.'**
  String get noticeRouteUnavailable;

  /// No description provided for @tripDeparted.
  ///
  /// In en, this message translates to:
  /// **'Departed'**
  String get tripDeparted;

  /// No description provided for @tripFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get tripFull;

  /// No description provided for @tripOnlyLeft.
  ///
  /// In en, this message translates to:
  /// **'Only {count} left'**
  String tripOnlyLeft(int count);

  /// No description provided for @tripSeatsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 seat left} other{{count} seats left}}'**
  String tripSeatsLeft(int count);

  /// No description provided for @tripSeatsFree.
  ///
  /// In en, this message translates to:
  /// **'{remaining} of {capacity} seats free'**
  String tripSeatsFree(int remaining, int capacity);

  /// Screen reader label of a bus in the list.
  ///
  /// In en, this message translates to:
  /// **'{time} bus, {status}'**
  String tripTileBookable(String time, String status);

  /// No description provided for @tripTileUnavailable.
  ///
  /// In en, this message translates to:
  /// **'{time} bus, {status}, cannot be booked'**
  String tripTileUnavailable(String time, String status);

  /// No description provided for @bookSeatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Book seats'**
  String get bookSeatsTitle;

  /// No description provided for @bookingWait.
  ///
  /// In en, this message translates to:
  /// **'Confirming your booking. Please wait a moment before going back.'**
  String get bookingWait;

  /// No description provided for @loadingBus.
  ///
  /// In en, this message translates to:
  /// **'Loading bus'**
  String get loadingBus;

  /// No description provided for @busNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Bus not found'**
  String get busNotFoundTitle;

  /// No description provided for @busNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'This departure is no longer listed. Pick another bus.'**
  String get busNotFoundMessage;

  /// No description provided for @bookedMessage.
  ///
  /// In en, this message translates to:
  /// **'Booked {seats} on the {time} bus. Booking ID {bookingId}'**
  String bookedMessage(String seats, String time, String bookingId);

  /// No description provided for @errorKept.
  ///
  /// In en, this message translates to:
  /// **'{message} Your details are kept.'**
  String errorKept(String message);

  /// No description provided for @errorKeptRetrySafe.
  ///
  /// In en, this message translates to:
  /// **'{message} Your details are kept, and trying again won\'t book you twice.'**
  String errorKeptRetrySafe(String message);

  /// No description provided for @busDepartedNotice.
  ///
  /// In en, this message translates to:
  /// **'This bus has already departed and can no longer be booked.'**
  String get busDepartedNotice;

  /// No description provided for @busFullNotice.
  ///
  /// In en, this message translates to:
  /// **'This bus is full. Please choose another departure.'**
  String get busFullNotice;

  /// No description provided for @pilgrimDetails.
  ///
  /// In en, this message translates to:
  /// **'Pilgrim details'**
  String get pilgrimDetails;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @mobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get mobileNumber;

  /// No description provided for @phoneHelper.
  ///
  /// In en, this message translates to:
  /// **'Used to find your bookings later'**
  String get phoneHelper;

  /// No description provided for @bookingInProgress.
  ///
  /// In en, this message translates to:
  /// **'Booking…'**
  String get bookingInProgress;

  /// No description provided for @bookSeatsButton.
  ///
  /// In en, this message translates to:
  /// **'Book {seats}'**
  String bookSeatsButton(String seats);

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the pilgrim\'s name'**
  String get nameRequired;

  /// No description provided for @nameTooShort.
  ///
  /// In en, this message translates to:
  /// **'Name must be at least {min} characters'**
  String nameTooShort(int min);

  /// No description provided for @nameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Name must be at most {max} characters'**
  String nameTooLong(int max);

  /// No description provided for @nameInvalidCharacters.
  ///
  /// In en, this message translates to:
  /// **'Use letters, spaces, dots, hyphens or apostrophes only'**
  String get nameInvalidCharacters;

  /// No description provided for @nameInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid name'**
  String get nameInvalid;

  /// No description provided for @phoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a mobile number'**
  String get phoneRequired;

  /// No description provided for @phoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 10-digit Indian mobile number'**
  String get phoneInvalid;

  /// No description provided for @seatsNoneLeft.
  ///
  /// In en, this message translates to:
  /// **'No seats are left on this bus'**
  String get seatsNoneLeft;

  /// No description provided for @seatsAtMost.
  ///
  /// In en, this message translates to:
  /// **'{max, plural, =1{You can book at most 1 seat} other{You can book at most {max} seats}}'**
  String seatsAtMost(int max);

  /// No description provided for @seatsAtLeastOne.
  ///
  /// In en, this message translates to:
  /// **'Choose at least 1 seat'**
  String get seatsAtLeastOne;

  /// No description provided for @seatsLabel.
  ///
  /// In en, this message translates to:
  /// **'Number of seats'**
  String get seatsLabel;

  /// No description provided for @seatsHelper.
  ///
  /// In en, this message translates to:
  /// **'Up to {max} on this bus'**
  String seatsHelper(int max);

  /// No description provided for @seatsHelperNone.
  ///
  /// In en, this message translates to:
  /// **'No seats left on this bus'**
  String get seatsHelperNone;

  /// No description provided for @fewerSeats.
  ///
  /// In en, this message translates to:
  /// **'Fewer seats'**
  String get fewerSeats;

  /// No description provided for @moreSeats.
  ///
  /// In en, this message translates to:
  /// **'More seats'**
  String get moreSeats;

  /// No description provided for @seatsSelected.
  ///
  /// In en, this message translates to:
  /// **'{seats} selected'**
  String seatsSelected(String seats);

  /// No description provided for @summarySeatsLeft.
  ///
  /// In en, this message translates to:
  /// **'{remaining} of {capacity} seats left'**
  String summarySeatsLeft(int remaining, int capacity);

  /// No description provided for @myBookingsTitle.
  ///
  /// In en, this message translates to:
  /// **'My bookings'**
  String get myBookingsTitle;

  /// No description provided for @showBookings.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get showBookings;

  /// No description provided for @showBookingsSemantics.
  ///
  /// In en, this message translates to:
  /// **'Show bookings'**
  String get showBookingsSemantics;

  /// No description provided for @findBookingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Find your bookings'**
  String get findBookingsTitle;

  /// No description provided for @findBookingsMessage.
  ///
  /// In en, this message translates to:
  /// **'Enter the mobile number you booked with. No account needed.'**
  String get findBookingsMessage;

  /// No description provided for @loadingBookings.
  ///
  /// In en, this message translates to:
  /// **'Loading your bookings'**
  String get loadingBookings;

  /// No description provided for @noBookingsTitle.
  ///
  /// In en, this message translates to:
  /// **'No bookings for {phone}'**
  String noBookingsTitle(String phone);

  /// No description provided for @noBookingsMessage.
  ///
  /// In en, this message translates to:
  /// **'Bookings made with this number will appear here.'**
  String get noBookingsMessage;

  /// Announced to screen readers after a lookup.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No bookings found} =1{1 booking found} other{{count} bookings found}}'**
  String bookingsFound(int count);

  /// No description provided for @upcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcoming;

  /// No description provided for @past.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get past;

  /// No description provided for @statusConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get statusConfirmed;

  /// No description provided for @statusCancelling.
  ///
  /// In en, this message translates to:
  /// **'Cancelling'**
  String get statusCancelling;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @statusDeparted.
  ///
  /// In en, this message translates to:
  /// **'Departed'**
  String get statusDeparted;

  /// No description provided for @statusSemantics.
  ///
  /// In en, this message translates to:
  /// **'Status: {status}'**
  String statusSemantics(String status);

  /// No description provided for @bookingWhen.
  ///
  /// In en, this message translates to:
  /// **'{date} · {time}'**
  String bookingWhen(String date, String time);

  /// No description provided for @bookingSeatsPassenger.
  ///
  /// In en, this message translates to:
  /// **'{seats} · {name}'**
  String bookingSeatsPassenger(String seats, String name);

  /// No description provided for @bookingIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Booking ID {id}'**
  String bookingIdLabel(String id);

  /// time includes the time zone, e.g. 8:00 AM IST.
  ///
  /// In en, this message translates to:
  /// **'Can\'t be cancelled: this bus left at {time}.'**
  String cannotCancelDeparted(String time);

  /// No description provided for @cancelBooking.
  ///
  /// In en, this message translates to:
  /// **'Cancel booking'**
  String get cancelBooking;

  /// No description provided for @cancelling.
  ///
  /// In en, this message translates to:
  /// **'Cancelling…'**
  String get cancelling;

  /// No description provided for @cancelBookingSemantics.
  ///
  /// In en, this message translates to:
  /// **'Cancel booking {id}'**
  String cancelBookingSemantics(String id);

  /// No description provided for @cancelDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this booking?'**
  String get cancelDialogTitle;

  /// No description provided for @cancelDialogBody.
  ///
  /// In en, this message translates to:
  /// **'{seats} from {origin} to {destination}, {when}.\n\nThe seats will be released for other pilgrims. This cannot be undone.'**
  String cancelDialogBody(
    String seats,
    String origin,
    String destination,
    String when,
  );

  /// No description provided for @keepBooking.
  ///
  /// In en, this message translates to:
  /// **'Keep booking'**
  String get keepBooking;

  /// No description provided for @cancelSucceeded.
  ///
  /// In en, this message translates to:
  /// **'Booking {id} cancelled. {seats} released.'**
  String cancelSucceeded(String id, String seats);

  /// No description provided for @cancelDeparted.
  ///
  /// In en, this message translates to:
  /// **'Booking {id} can\'t be cancelled: the bus has already left.'**
  String cancelDeparted(String id);

  /// No description provided for @cancelAlready.
  ///
  /// In en, this message translates to:
  /// **'Booking {id} was already cancelled.'**
  String cancelAlready(String id);

  /// No description provided for @cancelUnknown.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t confirm that booking {id} was cancelled. {message} It shows as booked; trying again is safe.'**
  String cancelUnknown(String id, String message);

  /// No description provided for @cancelFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t cancel booking {id}. {message} It\'s still booked.'**
  String cancelFailed(String id, String message);

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @sectionAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get sectionAppearance;

  /// No description provided for @themeTitle.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeTitle;

  /// No description provided for @themeHelp.
  ///
  /// In en, this message translates to:
  /// **'Dark saves battery at night; System follows your phone.'**
  String get themeHelp;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @languageHelp.
  ///
  /// In en, this message translates to:
  /// **'Dates follow the language too.'**
  String get languageHelp;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Phone\'s language'**
  String get languageSystem;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageMalayalam.
  ///
  /// In en, this message translates to:
  /// **'മലയാളം'**
  String get languageMalayalam;

  /// Tooltip and screen reader label of the language button in the top bar, with the language in use.
  ///
  /// In en, this message translates to:
  /// **'Language: {current}'**
  String languageMenuTooltip(String current);

  /// No description provided for @sectionPhone.
  ///
  /// In en, this message translates to:
  /// **'Your mobile number'**
  String get sectionPhone;

  /// No description provided for @rememberPhone.
  ///
  /// In en, this message translates to:
  /// **'Remember my mobile number'**
  String get rememberPhone;

  /// No description provided for @rememberPhoneHelp.
  ///
  /// In en, this message translates to:
  /// **'Fills in the booking form and My bookings. Kept only on this phone; turning this off forgets it.'**
  String get rememberPhoneHelp;

  /// No description provided for @savedNumber.
  ///
  /// In en, this message translates to:
  /// **'Saved number'**
  String get savedNumber;

  /// No description provided for @forget.
  ///
  /// In en, this message translates to:
  /// **'Forget'**
  String get forget;

  /// No description provided for @forgetSemantics.
  ///
  /// In en, this message translates to:
  /// **'Forget saved number'**
  String get forgetSemantics;

  /// No description provided for @phoneForgotten.
  ///
  /// In en, this message translates to:
  /// **'{phone} was removed from this phone.'**
  String phoneForgotten(String phone);

  /// No description provided for @sectionPermissions.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get sectionPermissions;

  /// No description provided for @noPermissionsTitle.
  ///
  /// In en, this message translates to:
  /// **'No permissions needed'**
  String get noPermissionsTitle;

  /// No description provided for @noPermissionsMessage.
  ///
  /// In en, this message translates to:
  /// **'TDB Shuttle doesn\'t ask to use anything on your phone. Booking needs only your name and mobile number, which you type in.'**
  String get noPermissionsMessage;

  /// No description provided for @permissionLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get permissionLocation;

  /// No description provided for @permissionCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get permissionCamera;

  /// No description provided for @permissionContacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get permissionContacts;

  /// No description provided for @permissionNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get permissionNotifications;

  /// No description provided for @notUsed.
  ///
  /// In en, this message translates to:
  /// **'Not used'**
  String get notUsed;

  /// No description provided for @openPhoneSettings.
  ///
  /// In en, this message translates to:
  /// **'Open phone settings for this app'**
  String get openPhoneSettings;

  /// No description provided for @openPhoneSettingsHelp.
  ///
  /// In en, this message translates to:
  /// **'Review permissions, storage and more'**
  String get openPhoneSettingsHelp;

  /// No description provided for @systemSettingsFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open your phone\'s settings. Open them from the phone\'s Settings app instead.'**
  String get systemSettingsFailed;

  /// No description provided for @sectionAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get sectionAbout;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @versionUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get versionUnknown;

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'{version} (build {build})'**
  String versionLabel(String version, String build);

  /// No description provided for @timesTitle.
  ///
  /// In en, this message translates to:
  /// **'Times'**
  String get timesTitle;

  /// No description provided for @timesMessage.
  ///
  /// In en, this message translates to:
  /// **'All departure times are in IST (India Standard Time), whatever time zone your phone is set to.'**
  String get timesMessage;

  /// No description provided for @noAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'No account needed'**
  String get noAccountTitle;

  /// No description provided for @noAccountMessage.
  ///
  /// In en, this message translates to:
  /// **'Your bookings are found by the mobile number used to book.'**
  String get noAccountMessage;

  /// No description provided for @licences.
  ///
  /// In en, this message translates to:
  /// **'Open-source licences'**
  String get licences;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ml'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ml':
      return AppLocalizationsMl();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
