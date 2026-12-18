import 'package:campus_nav/app/app.dart';
import 'package:campus_nav/app/locale_provider.dart';
import 'package:campus_nav/core/theme/app_typography.dart';
import 'package:campus_nav/core/widgets/navigation_widgets.dart';
import 'package:campus_nav/features/auth/auth_failure.dart';
import 'package:campus_nav/features/auth/auth_repository.dart';
import 'package:campus_nav/features/auth/auth_user.dart';
import 'package:campus_nav/features/campus/campus_models.dart';
import 'package:campus_nav/features/profile/profile_repository.dart';
import 'package:campus_nav/features/profile/user_profile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes/fake_auth_repository.dart';
import 'fakes/fake_profile_repository.dart';

/// A Google account that has finished onboarding as a visitor.
const visitorUser = AuthUser(
  uid: 'visitor-uid',
  email: 'visitor@gmail.com',
  displayName: 'Vee Visitor',
  emailVerified: true,
  method: SignInMethod.google,
);
const visitorProfile = UserProfile(
  name: 'Vee Visitor',
  email: 'visitor@gmail.com',
  method: SignInMethod.google,
  role: UserRole.visitor,
  onboardingComplete: true,
);

Future<void> pumpApp(
  WidgetTester tester, {
  String? savedLocale,
  AuthUser? signedInAs,
  FakeAuthRepository? auth,
  Map<String, UserProfile> profiles = const {},
}) async {
  // Phone-sized surface, like the 390 × 844 Figma frames.
  tester.view.physicalSize = const Size(390, 844) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues(
    savedLocale == null ? {} : {'locale': savedLocale},
  );
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        authRepositoryProvider.overrideWithValue(
          auth ?? FakeAuthRepository(signedInAs: signedInAs),
        ),
        profileRepositoryProvider.overrideWithValue(
          FakeProfileRepository(profiles),
        ),
      ],
      child: const CampusNavApp(),
    ),
  );
  await tester.pumpAndSettle();
}

/// Opens the app as an onboarded visitor (lands on Home).
Future<void> pumpSignedIn(WidgetTester tester, {String? savedLocale}) =>
    pumpApp(
      tester,
      savedLocale: savedLocale,
      signedInAs: visitorUser,
      profiles: {visitorUser.uid: visitorProfile},
    );

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).first);
  await tester.tap(find.text(text).first);
  await tester.pumpAndSettle();
}

void main() {
  // google_fonts would try to download fonts during tests.
  setUpAll(() => AppTypography.useGoogleFonts = false);

  testWidgets('opens on the welcome screen in English, left-to-right', (
    tester,
  ) async {
    await pumpApp(tester, savedLocale: 'en');
    expect(find.text('Campus Nav'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('Continue with Google'))),
      TextDirection.ltr,
    );
  });

  testWidgets('Arabic renders right-to-left', (tester) async {
    await pumpApp(tester, savedLocale: 'ar');
    final button = find.text('المتابعة باستخدام Google');
    expect(button, findsOneWidget);
    expect(Directionality.of(tester.element(button)), TextDirection.rtl);
  });

  group('welcome', () {
    testWidgets('Google sign-in goes to the first onboarding step', (
      tester,
    ) async {
      final auth = FakeAuthRepository();
      await pumpApp(tester, savedLocale: 'en', auth: auth);
      await tapText(tester, 'Continue with Google');
      expect(auth.calls, ['google']);
      expect(find.text('What best describes you?'), findsOneWidget);
    });

    testWidgets('closing the Google sheet stays on welcome', (tester) async {
      final auth = FakeAuthRepository()..googleAccount = null;
      await pumpApp(tester, savedLocale: 'en', auth: auth);
      await tapText(tester, 'Continue with Google');
      expect(find.text('Continue with Google'), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('a Google setup problem is explained', (tester) async {
      final auth = FakeAuthRepository()
        ..failWith = AuthFailure.googleNotConfigured;
      await pumpApp(tester, savedLocale: 'en', auth: auth);
      await tapText(tester, 'Continue with Google');
      expect(
        find.text('Google sign-in isn’t set up for this build yet.'),
        findsOneWidget,
      );
    });

    testWidgets('there is no Apple button in the demo', (tester) async {
      await pumpApp(tester, savedLocale: 'en');
      expect(find.text('Continue with Apple'), findsNothing);
      expect(find.text('Sign up with email'), findsOneWidget);
      expect(find.text('Sign in'), findsOneWidget);
    });
  });

  // TODO(Task 15): rewrite on the fake auth and profile repositories. The
  // onboarding answers now start empty, so this walk-through needs a
  // signed-in fake user that picks a faculty and major.
  testWidgets('welcome → role → academic → email → home tabs', skip: true, (
    tester,
  ) async {
    await pumpApp(tester, savedLocale: 'en');
    await tapText(tester, 'Continue with Google');
    expect(find.text('What best describes you?'), findsOneWidget);
    await tapText(tester, 'Student');
    expect(find.text('Tell us about your studies'), findsOneWidget);
    await tapText(tester, 'Continue');
    expect(find.text('Verify your university email'), findsOneWidget);
    await tapText(tester, 'Continue');
    expect(find.byType(AppTabBar), findsOneWidget);
    expect(find.text('Recent visits'), findsOneWidget);
  });

  testWidgets('an onboarded user opens straight onto Home', (tester) async {
    await pumpSignedIn(tester, savedLocale: 'en');
    expect(find.byType(AppTabBar), findsOneWidget);
    expect(find.text('Recent visits'), findsOneWidget);
  });

  testWidgets('Arabic search finds the Main Library', (tester) async {
    await pumpSignedIn(tester, savedLocale: 'en');
    await tapText(tester, 'Search');
    await tester.enterText(find.byType(TextField), 'مكتبه');
    await tester.pumpAndSettle();
    expect(find.text('Main Library'), findsWidgets);
    expect(find.text('Science Building'), findsNothing);
  });

  testWidgets('place → navigate → arrive → scan records a verified visit', (
    tester,
  ) async {
    await pumpSignedIn(tester, savedLocale: 'en');
    await tapText(tester, 'Search');
    await tapText(tester, 'Cafeteria');
    expect(find.text('Choose an entrance'), findsOneWidget);
    await tapText(tester, 'Navigate');
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    await tester.tap(find.text('You’ve arrived!'));
    // The scanner's sweep line repeats forever, so pump fixed frames.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Scan the QR code\nat the entrance'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Scan a QR code'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    expect(find.text('Directory'), findsOneWidget);
    expect(find.text('✓ Verified'), findsOneWidget);
  });

  testWidgets('history: swipe deletes a visit, clear all empties it', (
    tester,
  ) async {
    await pumpSignedIn(tester, savedLocale: 'en');
    await tapText(tester, 'History');
    expect(find.text('Student Services'), findsOneWidget);
    await tester.drag(find.text('Student Services'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Student Services'), findsNothing);
    expect(find.text('Visit removed'), findsOneWidget);

    await tapText(tester, 'Clear all');
    await tapText(tester, 'Delete');
    expect(find.text('No visits yet'), findsOneWidget);
  });

  testWidgets('switching language in Profile flips the app to Arabic', (
    tester,
  ) async {
    await pumpSignedIn(tester, savedLocale: 'en');
    await tapText(tester, 'Profile');
    await tapText(tester, 'Language');
    await tapText(tester, 'العربية');
    final title = find.text('الزيارات الأخيرة');
    await tapText(tester, 'الرئيسية');
    expect(title, findsOneWidget);
    expect(Directionality.of(tester.element(title)), TextDirection.rtl);
  });
}
