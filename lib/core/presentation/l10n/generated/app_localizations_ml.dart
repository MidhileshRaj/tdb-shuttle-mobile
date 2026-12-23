// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Malayalam (`ml`).
class AppLocalizationsMl extends AppLocalizations {
  AppLocalizationsMl([String locale = 'ml']) : super(locale);

  @override
  String get appTitle => 'TDB ഷട്ടിൽ';

  @override
  String get tabFindBus => 'ബസ് കണ്ടെത്തുക';

  @override
  String get tabMyBookings => 'എന്റെ ബുക്കിംഗുകൾ';

  @override
  String get tabSettings => 'ക്രമീകരണം';

  @override
  String get loading => 'ലോഡ് ചെയ്യുന്നു';

  @override
  String get somethingWentWrong => 'എന്തോ പിശക് സംഭവിച്ചു';

  @override
  String get tryAgain => 'വീണ്ടും ശ്രമിക്കുക';

  @override
  String get retry => 'വീണ്ടും ശ്രമിക്കുക';

  @override
  String get today => 'ഇന്ന്';

  @override
  String get tomorrow => 'നാളെ';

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
      other: '$count സീറ്റുകൾ',
      one: '1 സീറ്റ്',
    );
    return '$_temp0';
  }

  @override
  String routeName(String origin, String destination) {
    return '$origin → $destination';
  }

  @override
  String get notFoundTitle => 'പേജ് കണ്ടെത്തിയില്ല';

  @override
  String get notFoundMessage =>
      'ഈ ലിങ്ക് ആപ്പിലെ ഒന്നുമായും പൊരുത്തപ്പെടുന്നില്ല.';

  @override
  String get goHome => 'ഹോമിലേക്ക് പോകുക';

  @override
  String get failureNetwork =>
      'സെർവറുമായി ബന്ധപ്പെടാനായില്ല. കണക്ഷൻ പരിശോധിച്ച് വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get failureNotFound => 'നിങ്ങൾ തിരഞ്ഞത് കണ്ടെത്താനായില്ല.';

  @override
  String get failureValidation => 'ചില വിവരങ്ങൾ ശരിയല്ല. ഫോം പരിശോധിക്കുക.';

  @override
  String get failureTripDeparted => 'ഈ ബസ് ഇതിനകം പുറപ്പെട്ടു.';

  @override
  String get failureBusFull => 'ഈ ബസ് ഇപ്പോൾ നിറഞ്ഞു.';

  @override
  String failureSeatsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ഈ ബസിൽ $count സീറ്റുകൾ മാത്രമേ ബാക്കിയുള്ളൂ.',
      one: 'ഈ ബസിൽ 1 സീറ്റ് മാത്രമേ ബാക്കിയുള്ളൂ.',
    );
    return '$_temp0';
  }

  @override
  String get failureAlreadyCancelled => 'ഈ ബുക്കിംഗ് ഇതിനകം റദ്ദാക്കിയതാണ്.';

  @override
  String failureAlreadyPlaced(String seats, String bookingId) {
    return '$seats ബുക്ക് ചെയ്യാനുള്ള നിങ്ങളുടെ മുൻ അഭ്യർത്ഥന ഇതിനകം പൂർത്തിയായിരുന്നു (ബുക്കിംഗ് ഐഡി $bookingId). അതിനാൽ രണ്ടുതവണ ബുക്ക് ചെയ്തിട്ടില്ല.';
  }

  @override
  String get failureUnexpected => 'എന്തോ പിശക് സംഭവിച്ചു. വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get findShuttleTitle => 'ഷട്ടിൽ കണ്ടെത്തുക';

  @override
  String get shareTooltip => 'ഈ ബസുകളിലേക്കുള്ള ലിങ്ക് പകർത്തുക';

  @override
  String get linkCopied => 'ലിങ്ക് പകർത്തി. WhatsApp-ൽ പേസ്റ്റ് ചെയ്യുക.';

  @override
  String get sectionRoute => 'റൂട്ട്';

  @override
  String get sectionDate => 'തീയതി';

  @override
  String get sectionDepartures => 'പുറപ്പെടുന്ന ബസുകൾ';

  @override
  String departuresSubtitle(String route, String date) {
    return '$route · $date · സമയം IST-ൽ';
  }

  @override
  String get noRoutes => 'ഇപ്പോൾ റൂട്ടുകളൊന്നും ഷെഡ്യൂൾ ചെയ്തിട്ടില്ല.';

  @override
  String routeChipSemantics(String origin, String destination) {
    return 'റൂട്ട്: $origin മുതൽ $destination വരെ';
  }

  @override
  String get loadingRoutes => 'റൂട്ടുകൾ ലോഡ് ചെയ്യുന്നു';

  @override
  String get loadingDepartures => 'ബസുകൾ ലോഡ് ചെയ്യുന്നു';

  @override
  String get noBusesTitle => 'ഈ ദിവസം ബസുകളില്ല';

  @override
  String get noBusesMessage => 'മറ്റൊരു തീയതിയോ റൂട്ടോ നോക്കുക.';

  @override
  String get noticeLinkDatePast =>
      'ലിങ്കിലെ തീയതി കഴിഞ്ഞുപോയി. ഇന്നത്തെ ബസുകൾ കാണിക്കുന്നു.';

  @override
  String get noticeLinkDateTooFar =>
      'അടുത്ത 7 ദിവസത്തേക്ക് മാത്രമേ ബുക്കിംഗ് ഉള്ളൂ. ഇന്നത്തെ ബസുകൾ കാണിക്കുന്നു.';

  @override
  String get noticeLinkRouteInvalid => 'ലിങ്കിലെ റൂട്ട് തിരിച്ചറിയാനായില്ല.';

  @override
  String get noticeRouteUnavailable =>
      'ആ റൂട്ടിൽ ഇപ്പോൾ സർവീസില്ല. മറ്റൊരു റൂട്ട് കാണിക്കുന്നു.';

  @override
  String get tripDeparted => 'പുറപ്പെട്ടു';

  @override
  String get tripFull => 'നിറഞ്ഞു';

  @override
  String tripOnlyLeft(int count) {
    return '$count സീറ്റ് മാത്രം ബാക്കി';
  }

  @override
  String tripSeatsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count സീറ്റുകൾ ബാക്കി',
      one: '1 സീറ്റ് ബാക്കി',
    );
    return '$_temp0';
  }

  @override
  String tripSeatsFree(int remaining, int capacity) {
    return '$capacity-ൽ $remaining സീറ്റുകൾ ഒഴിവ്';
  }

  @override
  String tripTileBookable(String time, String status) {
    return '$time ബസ്, $status';
  }

  @override
  String tripTileUnavailable(String time, String status) {
    return '$time ബസ്, $status, ബുക്ക് ചെയ്യാനാവില്ല';
  }

  @override
  String get bookSeatsTitle => 'സീറ്റ് ബുക്ക് ചെയ്യുക';

  @override
  String get bookingWait =>
      'നിങ്ങളുടെ ബുക്കിംഗ് സ്ഥിരീകരിക്കുന്നു. തിരികെ പോകുന്നതിന് മുൻപ് അൽപ്പം കാത്തിരിക്കുക.';

  @override
  String get loadingBus => 'ബസ് വിവരങ്ങൾ ലോഡ് ചെയ്യുന്നു';

  @override
  String get busNotFoundTitle => 'ബസ് കണ്ടെത്തിയില്ല';

  @override
  String get busNotFoundMessage =>
      'ഈ ബസ് ഇപ്പോൾ ലിസ്റ്റിലില്ല. മറ്റൊരു ബസ് തിരഞ്ഞെടുക്കുക.';

  @override
  String bookedMessage(String seats, String time, String bookingId) {
    return '$time ബസിൽ $seats ബുക്ക് ചെയ്തു. ബുക്കിംഗ് ഐഡി $bookingId';
  }

  @override
  String errorKept(String message) {
    return '$message നിങ്ങൾ നൽകിയ വിവരങ്ങൾ നിലനിർത്തിയിട്ടുണ്ട്.';
  }

  @override
  String errorKeptRetrySafe(String message) {
    return '$message നിങ്ങൾ നൽകിയ വിവരങ്ങൾ നിലനിർത്തിയിട്ടുണ്ട്. വീണ്ടും ശ്രമിച്ചാലും രണ്ടുതവണ ബുക്ക് ആകില്ല.';
  }

  @override
  String get busDepartedNotice =>
      'ഈ ബസ് ഇതിനകം പുറപ്പെട്ടതിനാൽ ബുക്ക് ചെയ്യാനാവില്ല.';

  @override
  String get busFullNotice => 'ഈ ബസ് നിറഞ്ഞു. മറ്റൊരു ബസ് തിരഞ്ഞെടുക്കുക.';

  @override
  String get pilgrimDetails => 'തീർത്ഥാടകന്റെ വിവരങ്ങൾ';

  @override
  String get fullName => 'മുഴുവൻ പേര്';

  @override
  String get mobileNumber => 'മൊബൈൽ നമ്പർ';

  @override
  String get phoneHelper => 'പിന്നീട് ബുക്കിംഗുകൾ കണ്ടെത്താൻ ഉപയോഗിക്കുന്നു';

  @override
  String get bookingInProgress => 'ബുക്ക് ചെയ്യുന്നു…';

  @override
  String bookSeatsButton(String seats) {
    return '$seats ബുക്ക് ചെയ്യുക';
  }

  @override
  String get nameRequired => 'തീർത്ഥാടകന്റെ പേര് നൽകുക';

  @override
  String nameTooShort(int min) {
    return 'പേരിൽ കുറഞ്ഞത് $min അക്ഷരങ്ങൾ വേണം';
  }

  @override
  String nameTooLong(int max) {
    return 'പേരിൽ പരമാവധി $max അക്ഷരങ്ങൾ മാത്രം';
  }

  @override
  String get nameInvalidCharacters =>
      'അക്ഷരങ്ങൾ, സ്പേസ്, കുത്ത്, ഹൈഫൻ, അപ്പോസ്ട്രഫി എന്നിവ മാത്രം ഉപയോഗിക്കുക';

  @override
  String get nameInvalid => 'ശരിയായ പേര് നൽകുക';

  @override
  String get phoneRequired => 'മൊബൈൽ നമ്പർ നൽകുക';

  @override
  String get phoneInvalid => 'ശരിയായ 10 അക്ക ഇന്ത്യൻ മൊബൈൽ നമ്പർ നൽകുക';

  @override
  String get seatsNoneLeft => 'ഈ ബസിൽ സീറ്റുകൾ ബാക്കിയില്ല';

  @override
  String seatsAtMost(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: 'പരമാവധി $max സീറ്റുകൾ ബുക്ക് ചെയ്യാം',
      one: 'പരമാവധി 1 സീറ്റ് ബുക്ക് ചെയ്യാം',
    );
    return '$_temp0';
  }

  @override
  String get seatsAtLeastOne => 'കുറഞ്ഞത് 1 സീറ്റ് തിരഞ്ഞെടുക്കുക';

  @override
  String get seatsLabel => 'സീറ്റുകളുടെ എണ്ണം';

  @override
  String seatsHelper(int max) {
    return 'ഈ ബസിൽ പരമാവധി $max';
  }

  @override
  String get seatsHelperNone => 'ഈ ബസിൽ സീറ്റുകൾ ബാക്കിയില്ല';

  @override
  String get fewerSeats => 'സീറ്റ് കുറയ്ക്കുക';

  @override
  String get moreSeats => 'സീറ്റ് കൂട്ടുക';

  @override
  String seatsSelected(String seats) {
    return '$seats തിരഞ്ഞെടുത്തു';
  }

  @override
  String summarySeatsLeft(int remaining, int capacity) {
    return '$capacity-ൽ $remaining സീറ്റുകൾ ബാക്കി';
  }

  @override
  String get myBookingsTitle => 'എന്റെ ബുക്കിംഗുകൾ';

  @override
  String get showBookings => 'കാണിക്കുക';

  @override
  String get showBookingsSemantics => 'ബുക്കിംഗുകൾ കാണിക്കുക';

  @override
  String get findBookingsTitle => 'നിങ്ങളുടെ ബുക്കിംഗുകൾ കണ്ടെത്തുക';

  @override
  String get findBookingsMessage =>
      'ബുക്ക് ചെയ്ത മൊബൈൽ നമ്പർ നൽകുക. അക്കൗണ്ട് ആവശ്യമില്ല.';

  @override
  String get loadingBookings => 'നിങ്ങളുടെ ബുക്കിംഗുകൾ ലോഡ് ചെയ്യുന്നു';

  @override
  String noBookingsTitle(String phone) {
    return '$phone എന്ന നമ്പറിൽ ബുക്കിംഗുകളില്ല';
  }

  @override
  String get noBookingsMessage =>
      'ഈ നമ്പറിൽ ചെയ്യുന്ന ബുക്കിംഗുകൾ ഇവിടെ കാണാം.';

  @override
  String bookingsFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ബുക്കിംഗുകൾ കണ്ടെത്തി',
      one: '1 ബുക്കിംഗ് കണ്ടെത്തി',
      zero: 'ബുക്കിംഗുകളൊന്നും കണ്ടെത്തിയില്ല',
    );
    return '$_temp0';
  }

  @override
  String get upcoming => 'വരാനിരിക്കുന്നവ';

  @override
  String get past => 'കഴിഞ്ഞവ';

  @override
  String get statusConfirmed => 'സ്ഥിരീകരിച്ചു';

  @override
  String get statusCancelling => 'റദ്ദാക്കുന്നു';

  @override
  String get statusCancelled => 'റദ്ദാക്കി';

  @override
  String get statusDeparted => 'പുറപ്പെട്ടു';

  @override
  String statusSemantics(String status) {
    return 'നില: $status';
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
    return 'ബുക്കിംഗ് ഐഡി $id';
  }

  @override
  String cannotCancelDeparted(String time) {
    return 'റദ്ദാക്കാനാവില്ല: ഈ ബസ് $time-ന് പുറപ്പെട്ടു.';
  }

  @override
  String get cancelBooking => 'ബുക്കിംഗ് റദ്ദാക്കുക';

  @override
  String get cancelling => 'റദ്ദാക്കുന്നു…';

  @override
  String cancelBookingSemantics(String id) {
    return 'ബുക്കിംഗ് $id റദ്ദാക്കുക';
  }

  @override
  String get cancelDialogTitle => 'ഈ ബുക്കിംഗ് റദ്ദാക്കണോ?';

  @override
  String cancelDialogBody(
    String seats,
    String origin,
    String destination,
    String when,
  ) {
    return '$origin മുതൽ $destination വരെ $seats, $when.\n\nഈ സീറ്റുകൾ മറ്റ് തീർത്ഥാടകർക്ക് ലഭ്യമാകും. ഇത് പിൻവലിക്കാനാവില്ല.';
  }

  @override
  String get keepBooking => 'ബുക്കിംഗ് നിലനിർത്തുക';

  @override
  String cancelSucceeded(String id, String seats) {
    return 'ബുക്കിംഗ് $id റദ്ദാക്കി. $seats ഒഴിവായി.';
  }

  @override
  String cancelDeparted(String id) {
    return 'ബുക്കിംഗ് $id റദ്ദാക്കാനാവില്ല: ബസ് ഇതിനകം പുറപ്പെട്ടു.';
  }

  @override
  String cancelAlready(String id) {
    return 'ബുക്കിംഗ് $id ഇതിനകം റദ്ദാക്കിയതാണ്.';
  }

  @override
  String cancelUnknown(String id, String message) {
    return 'ബുക്കിംഗ് $id റദ്ദായോ എന്ന് സ്ഥിരീകരിക്കാനായില്ല. $message ഇപ്പോൾ ബുക്ക് ചെയ്തതായി കാണിക്കുന്നു; വീണ്ടും ശ്രമിക്കുന്നത് സുരക്ഷിതമാണ്.';
  }

  @override
  String cancelFailed(String id, String message) {
    return 'ബുക്കിംഗ് $id റദ്ദാക്കാനായില്ല. $message ബുക്കിംഗ് ഇപ്പോഴും നിലവിലുണ്ട്.';
  }

  @override
  String get settingsTitle => 'ക്രമീകരണങ്ങൾ';

  @override
  String get sectionAppearance => 'രൂപം';

  @override
  String get themeTitle => 'തീം';

  @override
  String get themeHelp =>
      'രാത്രിയിൽ ഡാർക്ക് ബാറ്ററി ലാഭിക്കും; സിസ്റ്റം നിങ്ങളുടെ ഫോണിന്റെ ക്രമീകരണം പിന്തുടരും.';

  @override
  String get themeSystem => 'സിസ്റ്റം';

  @override
  String get themeLight => 'ലൈറ്റ്';

  @override
  String get themeDark => 'ഡാർക്ക്';

  @override
  String get languageTitle => 'ഭാഷ';

  @override
  String get languageHelp => 'തീയതികളും ഈ ഭാഷയിൽ കാണിക്കും.';

  @override
  String get languageSystem => 'ഫോണിന്റെ ഭാഷ';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageMalayalam => 'മലയാളം';

  @override
  String languageMenuTooltip(String current) {
    return 'ഭാഷ: $current';
  }

  @override
  String get sectionPhone => 'നിങ്ങളുടെ മൊബൈൽ നമ്പർ';

  @override
  String get rememberPhone => 'എന്റെ മൊബൈൽ നമ്പർ ഓർമ്മിക്കുക';

  @override
  String get rememberPhoneHelp =>
      'ബുക്കിംഗ് ഫോമിലും എന്റെ ബുക്കിംഗുകളിലും സ്വയം പൂരിപ്പിക്കും. ഈ ഫോണിൽ മാത്രം സൂക്ഷിക്കുന്നു; ഇത് ഓഫാക്കിയാൽ നമ്പർ മറക്കും.';

  @override
  String get savedNumber => 'സേവ് ചെയ്ത നമ്പർ';

  @override
  String get forget => 'മറക്കുക';

  @override
  String get forgetSemantics => 'സേവ് ചെയ്ത നമ്പർ മറക്കുക';

  @override
  String phoneForgotten(String phone) {
    return '$phone ഈ ഫോണിൽ നിന്ന് നീക്കം ചെയ്തു.';
  }

  @override
  String get sectionPermissions => 'അനുമതികൾ';

  @override
  String get noPermissionsTitle => 'അനുമതികളൊന്നും ആവശ്യമില്ല';

  @override
  String get noPermissionsMessage =>
      'TDB ഷട്ടിൽ നിങ്ങളുടെ ഫോണിലെ ഒന്നും ഉപയോഗിക്കാൻ അനുമതി ചോദിക്കുന്നില്ല. ബുക്കിംഗിന് നിങ്ങൾ ടൈപ്പ് ചെയ്യുന്ന പേരും മൊബൈൽ നമ്പറും മാത്രം മതി.';

  @override
  String get permissionLocation => 'ലൊക്കേഷൻ';

  @override
  String get permissionCamera => 'ക്യാമറ';

  @override
  String get permissionContacts => 'കോൺടാക്റ്റുകൾ';

  @override
  String get permissionNotifications => 'അറിയിപ്പുകൾ';

  @override
  String get notUsed => 'ഉപയോഗിക്കുന്നില്ല';

  @override
  String get openPhoneSettings => 'ഈ ആപ്പിന്റെ ഫോൺ ക്രമീകരണങ്ങൾ തുറക്കുക';

  @override
  String get openPhoneSettingsHelp =>
      'അനുമതികൾ, സ്റ്റോറേജ് എന്നിവയും മറ്റും പരിശോധിക്കുക';

  @override
  String get systemSettingsFailed =>
      'ഫോണിന്റെ ക്രമീകരണങ്ങൾ തുറക്കാനായില്ല. ഫോണിലെ Settings ആപ്പിൽ നിന്ന് തുറക്കുക.';

  @override
  String get sectionAbout => 'ആപ്പിനെക്കുറിച്ച്';

  @override
  String get version => 'പതിപ്പ്';

  @override
  String get versionUnknown => 'അറിയില്ല';

  @override
  String versionLabel(String version, String build) {
    return '$version (ബിൽഡ് $build)';
  }

  @override
  String get timesTitle => 'സമയം';

  @override
  String get timesMessage =>
      'എല്ലാ പുറപ്പെടൽ സമയങ്ങളും IST (ഇന്ത്യൻ സ്റ്റാൻഡേർഡ് ടൈം) പ്രകാരമാണ്, നിങ്ങളുടെ ഫോൺ ഏത് സമയമേഖലയിലായാലും.';

  @override
  String get noAccountTitle => 'അക്കൗണ്ട് ആവശ്യമില്ല';

  @override
  String get noAccountMessage =>
      'ബുക്ക് ചെയ്യാൻ ഉപയോഗിച്ച മൊബൈൽ നമ്പർ വഴി നിങ്ങളുടെ ബുക്കിംഗുകൾ കണ്ടെത്തും.';

  @override
  String get licences => 'ഓപ്പൺ സോഴ്സ് ലൈസൻസുകൾ';
}
