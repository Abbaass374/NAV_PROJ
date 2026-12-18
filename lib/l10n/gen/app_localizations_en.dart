// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Campus Nav';

  @override
  String get welcomeTagline => 'Find your way around campus';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get continueWithApple => 'Continue with Apple';

  @override
  String get roleQuestion => 'What best describes you?';

  @override
  String get roleInstructions =>
      'Choose your role to get started with a personalized experience.';

  @override
  String get roleStudent => 'Student';

  @override
  String get roleStudentDescription =>
      'Access courses, buildings, and campus services.';

  @override
  String get roleStaff => 'Staff';

  @override
  String get roleStaffDescription => 'Find offices, meetings, and resources.';

  @override
  String get roleVisitor => 'Visitor';

  @override
  String get roleVisitorDescription => 'Explore the campus and key locations.';

  @override
  String get academicTitle => 'Tell us about your studies';

  @override
  String get faculty => 'Faculty';

  @override
  String get major => 'Major';

  @override
  String get studyYear => 'Study Year';

  @override
  String get selectPlaceholder => 'Select';

  @override
  String studyYearValue(String year) {
    String _temp0 = intl.Intl.selectLogic(year, {
      '1': '1st Year',
      '2': '2nd Year',
      '3': '3rd Year',
      'other': '${year}th Year',
    });
    return '$_temp0';
  }

  @override
  String get continueButton => 'Continue';

  @override
  String get verifyEmailTitle => 'Verify your university email';

  @override
  String get verifyEmailInstructions =>
      'This helps us confirm your identity and give you access to more features.';

  @override
  String get verified => 'Verified';

  @override
  String get useAnotherEmail => 'Use another email';

  @override
  String get comingSoon => 'Coming in a later version';

  @override
  String get tabHome => 'Home';

  @override
  String get tabSearch => 'Search';

  @override
  String get tabHistory => 'History';

  @override
  String get tabProfile => 'Profile';

  @override
  String get searchHint => 'Where do you want to go?';

  @override
  String get scanQr => 'Scan a QR code';

  @override
  String get categoryAcademic => 'Academic';

  @override
  String get categoryLabs => 'Labs';

  @override
  String get categoryServices => 'Services';

  @override
  String get categoryFood => 'Food';

  @override
  String get categoryLibrary => 'Library';

  @override
  String get recentVisits => 'Recent visits';

  @override
  String get noRecentVisits => 'Places you visit will show up here.';

  @override
  String get filterAll => 'All';

  @override
  String get filterBuildings => 'Buildings';

  @override
  String get filterRooms => 'Rooms';

  @override
  String get filterServices => 'Services';

  @override
  String get filterLabs => 'Labs';

  @override
  String noResults(String query) {
    return 'No places match “$query”';
  }

  @override
  String get overview => 'Overview';

  @override
  String get entrances => 'Entrances';

  @override
  String get hours => 'Hours';

  @override
  String get chooseEntrance => 'Choose an entrance';

  @override
  String get recommended => 'Recommended';

  @override
  String get navigate => 'Navigate';

  @override
  String get about => 'About';

  @override
  String get location => 'Location';

  @override
  String inBuilding(String floor, String building) {
    return '$floor · $building';
  }

  @override
  String get openBuilding => 'Open building';

  @override
  String routeEta(String duration, String time) {
    return '$duration · ETA $time';
  }

  @override
  String get arrivedTitle => 'You’ve arrived!';

  @override
  String get recenter => 'Recenter';

  @override
  String get endRoute => 'End route';

  @override
  String get scanTitle => 'Scan the QR code\nat the entrance';

  @override
  String get scanDemoHint => 'Demo: tap the frame to simulate a scan';

  @override
  String get flash => 'Flash';

  @override
  String get qrEntryTitle => 'Opening building…';

  @override
  String get directory => 'Directory';

  @override
  String get details => 'Details';

  @override
  String get indoorMapSoon => 'Indoor map coming soon';

  @override
  String get placesOnFloor => 'Places on this floor';

  @override
  String get visitHistory => 'Visit History';

  @override
  String get clearAll => 'Clear all';

  @override
  String get clearAllTitle => 'Clear all visits?';

  @override
  String get clearAllBody => 'This removes your whole visit history.';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get visitDeleted => 'Visit removed';

  @override
  String get undo => 'Undo';

  @override
  String get noVisits => 'No visits yet';

  @override
  String get noVisitsBody =>
      'Scan the QR code at a building entrance to record a visit.';

  @override
  String get verifiedVisit => 'Verified visit';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String daysAgo(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText days ago',
      one: 'Yesterday',
    );
    return '$_temp0';
  }

  @override
  String weeksAgo(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText weeks ago',
      one: '1 week ago',
    );
    return '$_temp0';
  }

  @override
  String minutes(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText min',
      one: '1 min',
    );
    return '$_temp0';
  }

  @override
  String kilometres(String value) {
    return '$value km';
  }

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get arabic => 'العربية';

  @override
  String get notifications => 'Notifications';

  @override
  String get accountSecurity => 'Account & Security';

  @override
  String get helpSupport => 'Help & Support';

  @override
  String get aboutApp => 'About Campus Nav';

  @override
  String get logOut => 'Log Out';

  @override
  String get back => 'Back';
}
