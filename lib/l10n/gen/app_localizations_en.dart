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
      'We’ll email you a 6-digit code to confirm you’re part of E-JUST.';

  @override
  String get verified => 'Verified';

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

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get signUpWithEmail => 'Sign up with email';

  @override
  String get haveAccountPrompt => 'Already have an account?';

  @override
  String get signInLink => 'Sign in';

  @override
  String get signUpTitle => 'Create your account';

  @override
  String get signUpSubtitle =>
      'Use your university email to get the most out of Campus Nav.';

  @override
  String get nameLabel => 'Full name';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get confirmPasswordLabel => 'Confirm password';

  @override
  String get createAccountButton => 'Create account';

  @override
  String get signInTitle => 'Welcome back';

  @override
  String get signInSubtitle => 'Sign in to continue.';

  @override
  String get signInButton => 'Sign in';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get resetPasswordTitle => 'Reset your password';

  @override
  String get resetPasswordInstructions =>
      'We’ll email you a link to choose a new password.';

  @override
  String get sendResetLink => 'Send link';

  @override
  String resetPasswordSent(String email) {
    return 'If an account exists for $email, a reset link is on its way.';
  }

  @override
  String get noAccountPrompt => 'Don’t have an account?';

  @override
  String get signUpLink => 'Sign up';

  @override
  String get errorRequired => 'This field is required';

  @override
  String get errorInvalidEmail => 'Enter a valid email address';

  @override
  String errorPasswordTooShort(int count) {
    return 'Use at least $count characters';
  }

  @override
  String get errorPasswordsDontMatch => 'Passwords don’t match';

  @override
  String get errorTooLong => 'This is too long';

  @override
  String get authInvalidCredentials => 'Wrong email or password.';

  @override
  String get authEmailInUse =>
      'An account with this email already exists. Try signing in.';

  @override
  String get authWeakPassword => 'That password is too weak. Try a longer one.';

  @override
  String get authUserDisabled => 'This account has been disabled.';

  @override
  String get authNetwork =>
      'No internet connection. Check your connection and try again.';

  @override
  String get authTooManyRequests =>
      'Too many attempts. Wait a moment and try again.';

  @override
  String get authGoogleNotConfigured =>
      'Google sign-in isn’t set up for this build yet.';

  @override
  String get authUnknown => 'Something went wrong. Please try again.';

  @override
  String get saveFailed =>
      'Couldn’t save. Check your connection and try again.';

  @override
  String get skipForNow => 'Skip for now';

  @override
  String get errorInvalidPhone =>
      'Enter an Egyptian mobile number, like 010 1234 5678';

  @override
  String errorTooYoung(int age) {
    return 'You need to be at least $age to use the app';
  }

  @override
  String get errorInvalidDateOfBirth => 'Check the date of birth';

  @override
  String get errorNotUniversityEmail =>
      'Use your E-JUST email (ending in @ejust.edu.eg)';

  @override
  String get profileDetailsTitle => 'Complete your profile';

  @override
  String get profileDetailsInstructions =>
      'We use these to set up your account. Only you can see them.';

  @override
  String get dateOfBirthLabel => 'Date of birth';

  @override
  String ageValue(int age) {
    return '$age years old';
  }

  @override
  String get phoneLabel => 'Mobile number';

  @override
  String get phoneHint => '010 1234 5678';

  @override
  String get uniEmailLabel => 'University email';

  @override
  String get uniEmailHint => 'name@ejust.edu.eg';

  @override
  String get sendCode => 'Send code';

  @override
  String get codeSentTo => 'We sent a 6-digit code to';

  @override
  String get codeLabel => '6-digit code';

  @override
  String get verifyCodeButton => 'Verify';

  @override
  String get resendCode => 'Resend code';

  @override
  String get codeSent => 'Code sent.';

  @override
  String get changeEmail => 'Use a different email';

  @override
  String get codeHelp =>
      'It can take a minute to arrive. Check your spam folder too. The code works for 10 minutes.';

  @override
  String get uniEmailTaken =>
      'This email is already verified on another account.';

  @override
  String wrongCode(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wrong code. $count tries left.',
      one: 'Wrong code. 1 try left.',
    );
    return '$_temp0';
  }

  @override
  String get codeExpired => 'This code has expired. Send a new one.';

  @override
  String get tooManyCodeTries => 'Too many wrong tries. Send a new code.';

  @override
  String waitBeforeResend(int seconds) {
    return 'Wait $seconds seconds before sending another code.';
  }

  @override
  String get dailyCodeLimit =>
      'You’ve reached today’s limit. Try again tomorrow.';

  @override
  String get codesUnavailable =>
      'Email codes aren’t available yet. You can skip for now.';
}
