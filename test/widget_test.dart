import 'package:campus_nav/app/app.dart';
import 'package:campus_nav/app/locale_provider.dart';
import 'package:campus_nav/core/theme/app_typography.dart';
import 'package:campus_nav/core/widgets/app_button.dart';
import 'package:campus_nav/core/widgets/navigation_widgets.dart';
import 'package:campus_nav/features/auth/auth_failure.dart';
import 'package:campus_nav/features/auth/auth_repository.dart';
import 'package:campus_nav/features/auth/auth_user.dart';
import 'package:campus_nav/features/campus/campus_models.dart';
import 'package:campus_nav/features/profile/profile_repository.dart';
import 'package:campus_nav/features/profile/uni_email_repository.dart';
import 'package:campus_nav/features/profile/user_profile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes/fake_auth_repository.dart';
import 'fakes/fake_profile_repository.dart';
import 'fakes/fake_uni_email_repository.dart';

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
  FakeProfileRepository? profileRepository,
  FakeUniEmailRepository? uniEmail,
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
          profileRepository ?? FakeProfileRepository(profiles),
        ),
        uniEmailRepositoryProvider.overrideWithValue(
          uniEmail ?? FakeUniEmailRepository(),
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

  group('sign up and sign in', () {
    Future<void> fill(WidgetTester tester, List<String> values) async {
      for (var i = 0; i < values.length; i++) {
        await tester.enterText(find.byType(TextField).at(i), values[i]);
      }
      await tester.pump();
    }

    testWidgets('sign-up checks the fields before calling Firebase', (
      tester,
    ) async {
      final auth = FakeAuthRepository();
      await pumpApp(tester, savedLocale: 'en', auth: auth);
      await tapText(tester, 'Sign up with email');
      await fill(tester, ['Mo', 'not-an-email', '123', '1234']);
      await tapText(tester, 'Create account');
      expect(find.text('Enter a valid email address'), findsOneWidget);
      expect(find.text('Use at least 8 characters'), findsOneWidget);
      expect(find.text('Passwords don’t match'), findsOneWidget);
      expect(auth.calls, isEmpty);
    });

    testWidgets('sign-up creates the account and saves the typed name', (
      tester,
    ) async {
      final auth = FakeAuthRepository();
      final profiles = FakeProfileRepository();
      await pumpApp(
        tester,
        savedLocale: 'en',
        auth: auth,
        profileRepository: profiles,
      );
      await tapText(tester, 'Sign up with email');
      await fill(tester, [
        'Mohamed Ahmed',
        'mo@ejust.edu.eg',
        'secret123',
        'secret123',
      ]);
      await tapText(tester, 'Create account');
      expect(auth.calls, ['signUp:mo@ejust.edu.eg']);
      expect(find.text('What best describes you?'), findsOneWidget);
      expect(profiles.profileOf('uid-mo@ejust.edu.eg')!.name, 'Mohamed Ahmed');
    });

    testWidgets('an email that is already used is shown on the email field', (
      tester,
    ) async {
      final auth = FakeAuthRepository()..failWith = AuthFailure.emailInUse;
      await pumpApp(tester, savedLocale: 'en', auth: auth);
      await tapText(tester, 'Sign up with email');
      await fill(tester, ['Mo', 'mo@ejust.edu.eg', 'secret123', 'secret123']);
      await tapText(tester, 'Create account');
      expect(
        find.text('An account with this email already exists. Try signing in.'),
        findsOneWidget,
      );
      expect(find.text('Create your account'), findsOneWidget);
    });

    testWidgets('wrong password on sign-in', (tester) async {
      final auth = FakeAuthRepository()
        ..failWith = AuthFailure.invalidCredentials;
      await pumpApp(tester, savedLocale: 'en', auth: auth);
      await tapText(tester, 'Sign in');
      await fill(tester, ['mo@ejust.edu.eg', 'wrong']);
      await tester.tap(find.widgetWithText(AppButton, 'Sign in'));
      await tester.pumpAndSettle();
      expect(find.text('Wrong email or password.'), findsOneWidget);
    });

    testWidgets('sign-in with the right password goes on', (tester) async {
      final auth = FakeAuthRepository();
      await pumpApp(tester, savedLocale: 'en', auth: auth);
      await tapText(tester, 'Sign in');
      await fill(tester, ['mo@ejust.edu.eg', 'secret123']);
      await tester.tap(find.widgetWithText(AppButton, 'Sign in'));
      await tester.pumpAndSettle();
      expect(auth.calls, ['signIn:mo@ejust.edu.eg']);
      expect(find.text('What best describes you?'), findsOneWidget);
    });

    testWidgets('forgot password sends the reset email', (tester) async {
      final auth = FakeAuthRepository();
      await pumpApp(tester, savedLocale: 'en', auth: auth);
      await tapText(tester, 'Sign in');
      await fill(tester, ['mo@ejust.edu.eg']);
      await tapText(tester, 'Forgot password?');
      await tapText(tester, 'Send link');
      expect(auth.calls, ['reset:mo@ejust.edu.eg']);
      expect(
        find.text(
          'If an account exists for mo@ejust.edu.eg, a reset link is on its way.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('Arabic sign-in is right-to-left, the email stays LTR', (
      tester,
    ) async {
      await pumpApp(tester, savedLocale: 'ar');
      await tapText(tester, 'تسجيل الدخول');
      final title = find.text('مرحبًا بعودتك');
      expect(title, findsOneWidget);
      expect(Directionality.of(tester.element(title)), TextDirection.rtl);
      final email = tester.widget<EditableText>(
        find.byType(EditableText).first,
      );
      expect(email.textDirection, TextDirection.ltr);
    });
  });

  group('onboarding', () {
    const emailUser = AuthUser(
      uid: 'email-uid',
      email: 'mo@ejust.edu.eg',
      displayName: 'Mo',
      method: SignInMethod.password,
    );
    const googleUser = AuthUser(
      uid: 'google-uid',
      email: 'mo@gmail.com',
      displayName: 'Mo',
      emailVerified: true,
      method: SignInMethod.google,
    );

    /// "Complete your profile": keeps the pre-filled name, picks the
    /// date the picker opens on (18 years ago) and types [phone].
    Future<void> fillDetails(
      WidgetTester tester, {
      String phone = '010 1234 5678',
    }) async {
      expect(find.text('Complete your profile'), findsOneWidget);
      await tapText(tester, 'Date of birth');
      await tapText(tester, 'OK');
      await tester.enterText(find.byType(TextField).at(1), phone);
      await tapText(tester, 'Continue');
    }

    Future<void> pickStudies(WidgetTester tester) async {
      expect(find.text('Tell us about your studies'), findsOneWidget);
      await tapText(tester, 'Faculty');
      await tapText(tester, 'Engineering');
      await tapText(tester, 'Major');
      await tapText(tester, 'Computer Science');
      await tapText(tester, 'Continue');
    }

    /// A code service whose success marks [uid]'s profile verified, the
    /// way the server does.
    FakeUniEmailRepository codeService(
      FakeProfileRepository profiles,
      String uid,
    ) => FakeUniEmailRepository(
      onVerified: (email) => profiles.update(uid, {
        'uniEmail': email,
        'uniEmailVerified': true,
      }),
    );

    testWidgets(
      'Google account: role → details → studies → code → verified → home',
      (tester) async {
        final profiles = FakeProfileRepository();
        final codes = codeService(profiles, googleUser.uid);
        await pumpApp(
          tester,
          savedLocale: 'en',
          auth: FakeAuthRepository(signedInAs: googleUser),
          profileRepository: profiles,
          uniEmail: codes,
        );
        await tapText(tester, 'Student');
        // The Google name is pre-filled.
        expect(find.widgetWithText(TextField, 'Mo'), findsOneWidget);
        await fillDetails(tester);
        await pickStudies(tester);

        expect(find.text('Verify your university email'), findsOneWidget);
        // A Gmail account isn't pre-filled.
        await tester.enterText(find.byType(TextField), 'Mo.Ahmed@EJUST.edu.eg');
        await tapText(tester, 'Send code');
        expect(codes.calls, ['send:mo.ahmed@ejust.edu.eg']);
        expect(find.text('We sent a 6-digit code to'), findsOneWidget);
        expect(find.text('mo.ahmed@ejust.edu.eg'), findsOneWidget);

        await tester.enterText(find.byType(TextField), '123456');
        await tester.pump(); // Verify turns on once 6 digits are in.
        await tapText(tester, 'Verify');
        expect(find.text('✓ Verified'), findsOneWidget);
        await tapText(tester, 'Continue');
        expect(find.byType(AppTabBar), findsOneWidget);

        final saved = profiles.profileOf(googleUser.uid)!;
        expect(saved.role, UserRole.student);
        expect(saved.phone, '+201012345678');
        expect(saved.dateOfBirth, isNotNull);
        expect(saved.facultyCode, 'ENG');
        expect(saved.majorCode, 'CS');
        expect(saved.uniEmail, 'mo.ahmed@ejust.edu.eg');
        expect(saved.uniEmailVerified, isTrue);
        expect(saved.onboardingComplete, isTrue);
      },
    );

    testWidgets('email account: the E-JUST address is pre-filled; skip', (
      tester,
    ) async {
      final profiles = FakeProfileRepository();
      final codes = codeService(profiles, emailUser.uid);
      await pumpApp(
        tester,
        savedLocale: 'en',
        auth: FakeAuthRepository(signedInAs: emailUser),
        profileRepository: profiles,
        uniEmail: codes,
      );
      await tapText(tester, 'Student');
      await fillDetails(tester);
      await pickStudies(tester);
      expect(find.widgetWithText(TextField, 'mo@ejust.edu.eg'), findsOneWidget);
      await tapText(tester, 'Skip for now');
      expect(find.byType(AppTabBar), findsOneWidget);
      expect(codes.calls, isEmpty);

      final saved = profiles.profileOf(emailUser.uid)!;
      expect(saved.uniEmailVerified, isFalse);
      expect(saved.onboardingComplete, isTrue);
    });

    testWidgets('details are checked before anything is saved', (
      tester,
    ) async {
      final profiles = FakeProfileRepository();
      await pumpApp(
        tester,
        savedLocale: 'en',
        auth: FakeAuthRepository(signedInAs: emailUser),
        profileRepository: profiles,
      );
      await tapText(tester, 'Staff');
      await tester.enterText(find.byType(TextField).at(0), ' ');
      await tester.enterText(find.byType(TextField).at(1), '0223456789');
      await tapText(tester, 'Continue');
      // Name and date of birth are both missing.
      expect(find.text('This field is required'), findsNWidgets(2));
      expect(
        find.text('Enter an Egyptian mobile number, like 010 1234 5678'),
        findsOneWidget,
      );
      expect(find.text('Complete your profile'), findsOneWidget);
      expect(profiles.updates.map((u) => u.$2.keys.single), ['role']);
    });

    testWidgets('a non-E-JUST address is refused before sending', (
      tester,
    ) async {
      final codes = FakeUniEmailRepository();
      await pumpApp(
        tester,
        savedLocale: 'en',
        auth: FakeAuthRepository(signedInAs: googleUser),
        uniEmail: codes,
      );
      await tapText(tester, 'Student');
      await fillDetails(tester);
      await pickStudies(tester);
      await tester.enterText(find.byType(TextField), 'mo@gmail.com');
      await tapText(tester, 'Send code');
      expect(
        find.text('Use your E-JUST email (ending in @ejust.edu.eg)'),
        findsOneWidget,
      );
      expect(codes.calls, isEmpty);
    });

    testWidgets('a wrong code says how many tries are left', (tester) async {
      final codes = FakeUniEmailRepository();
      await pumpApp(
        tester,
        savedLocale: 'en',
        auth: FakeAuthRepository(signedInAs: emailUser),
        uniEmail: codes,
      );
      await tapText(tester, 'Student');
      await fillDetails(tester);
      await pickStudies(tester);
      await tapText(tester, 'Send code');
      await tester.enterText(find.byType(TextField), '000000');
      await tester.pump(); // Verify turns on once 6 digits are in.
      await tapText(tester, 'Verify');
      expect(find.text('Wrong code. 4 tries left.'), findsOneWidget);
      expect(find.text('We sent a 6-digit code to'), findsOneWidget);
    });

    testWidgets('server refusals are explained', (tester) async {
      final codes = FakeUniEmailRepository()
        ..sendFailure = UniEmailFailure.emailTaken;
      await pumpApp(
        tester,
        savedLocale: 'en',
        auth: FakeAuthRepository(signedInAs: emailUser),
        uniEmail: codes,
      );
      await tapText(tester, 'Student');
      await fillDetails(tester);
      await pickStudies(tester);
      await tapText(tester, 'Send code');
      expect(
        find.text('This email is already verified on another account.'),
        findsOneWidget,
      );

      codes.sendFailure = UniEmailFailure.unavailable;
      await tapText(tester, 'Send code');
      expect(
        find.text('Email codes aren’t available yet. You can skip for now.'),
        findsOneWidget,
      );
      expect(find.text('Verify your university email'), findsOneWidget);
    });

    testWidgets('visitors finish on the details step', (tester) async {
      final profiles = FakeProfileRepository();
      await pumpApp(
        tester,
        savedLocale: 'en',
        auth: FakeAuthRepository(signedInAs: emailUser),
        profileRepository: profiles,
      );
      await tapText(tester, 'Visitor');
      await fillDetails(tester, phone: '+20 15 1234 5678');
      expect(find.byType(AppTabBar), findsOneWidget);
      final saved = profiles.profileOf(emailUser.uid)!;
      expect(saved.phone, '+201512345678');
      expect(saved.onboardingComplete, isTrue);
    });

    testWidgets('Arabic details: the phone number stays left-to-right', (
      tester,
    ) async {
      await pumpApp(
        tester,
        savedLocale: 'ar',
        auth: FakeAuthRepository(signedInAs: emailUser),
      );
      await tapText(tester, 'زائر');
      final title = find.text('أكمل ملفك الشخصي');
      expect(title, findsOneWidget);
      expect(Directionality.of(tester.element(title)), TextDirection.rtl);
      final phone = tester.widget<EditableText>(
        find.byType(EditableText).at(1),
      );
      expect(phone.textDirection, TextDirection.ltr);
    });

    testWidgets('back on the first step signs out', (tester) async {
      final auth = FakeAuthRepository(signedInAs: emailUser);
      await pumpApp(tester, savedLocale: 'en', auth: auth);
      await tester.tap(find.byType(PlainBackButton));
      await tester.pumpAndSettle();
      expect(auth.calls, ['signOut']);
      expect(find.text('Continue with Google'), findsOneWidget);
    });

    testWidgets('reopening the app resumes at the unfinished step', (
      tester,
    ) async {
      await pumpApp(
        tester,
        savedLocale: 'en',
        signedInAs: emailUser,
        profiles: {
          emailUser.uid: const UserProfile(
            name: 'Mo',
            email: 'mo@ejust.edu.eg',
            role: UserRole.staff,
          ),
        },
      );
      expect(find.text('Complete your profile'), findsOneWidget);
    });

    testWidgets('…and skips the details once they are saved', (tester) async {
      await pumpApp(
        tester,
        savedLocale: 'en',
        signedInAs: emailUser,
        profiles: {
          emailUser.uid: UserProfile(
            name: 'Mo',
            email: 'mo@ejust.edu.eg',
            role: UserRole.staff,
            phone: '+201012345678',
            dateOfBirth: DateTime(1990, 3, 4),
          ),
        },
      );
      expect(find.text('Tell us about your studies'), findsOneWidget);
    });
  });

  testWidgets('an onboarded user opens straight onto Home', (tester) async {
    await pumpSignedIn(tester, savedLocale: 'en');
    expect(find.byType(AppTabBar), findsOneWidget);
    expect(find.text('Recent visits'), findsOneWidget);
  });

  testWidgets('Home shows only the categories that have places', (
    tester,
  ) async {
    await pumpSignedIn(tester, savedLocale: 'en');
    expect(find.text('Academic'), findsOneWidget);
    expect(find.text('Library'), findsWidgets);
    expect(find.text('Labs'), findsNothing);
    expect(find.text('Food'), findsNothing);
  });

  testWidgets('Arabic search finds the Library', (tester) async {
    await pumpSignedIn(tester, savedLocale: 'en');
    await tapText(tester, 'Search');
    await tester.enterText(find.byType(TextField), 'مكتبه');
    await tester.pumpAndSettle();
    expect(find.text('Library'), findsWidgets);
    expect(find.text('Red Hall'), findsNothing);
  });

  testWidgets('place → navigate → arrive → scan records a verified visit', (
    tester,
  ) async {
    await pumpSignedIn(tester, savedLocale: 'en');
    await tapText(tester, 'Search');
    await tapText(tester, 'Red Hall');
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
    expect(find.text('Administrative Building'), findsOneWidget);
    await tester.drag(
      find.text('Administrative Building'),
      const Offset(-500, 0),
    );
    await tester.pumpAndSettle();
    expect(find.text('Administrative Building'), findsNothing);
    expect(find.text('Visit removed'), findsOneWidget);

    await tapText(tester, 'Clear all');
    await tapText(tester, 'Delete');
    expect(find.text('No visits yet'), findsOneWidget);
  });

  testWidgets('Profile shows the real account and Log Out signs out', (
    tester,
  ) async {
    final auth = FakeAuthRepository(signedInAs: visitorUser);
    await pumpApp(
      tester,
      savedLocale: 'en',
      auth: auth,
      profiles: {visitorUser.uid: visitorProfile},
    );
    await tapText(tester, 'Profile');
    expect(find.text('Vee Visitor'), findsOneWidget);
    expect(find.text('visitor@gmail.com'), findsOneWidget);
    expect(find.text('VV'), findsOneWidget);
    expect(find.text('✓ Verified'), findsNothing);
    await tapText(tester, 'Log Out');
    expect(auth.calls, ['signOut']);
    expect(find.text('Continue with Google'), findsOneWidget);
  });

  testWidgets('Profile shows a verified university email', (tester) async {
    await pumpApp(
      tester,
      savedLocale: 'en',
      signedInAs: visitorUser,
      profiles: {
        visitorUser.uid: const UserProfile(
          name: 'Vee Visitor',
          email: 'visitor@gmail.com',
          method: SignInMethod.google,
          role: UserRole.staff,
          facultyCode: 'ENG',
          majorCode: 'CS',
          uniEmail: 'vee@ejust.edu.eg',
          uniEmailVerified: true,
          onboardingComplete: true,
        ),
      },
    );
    await tapText(tester, 'Profile');
    expect(find.text('vee@ejust.edu.eg'), findsOneWidget);
    expect(find.text('✓ Verified'), findsOneWidget);
  });

  testWidgets('the chosen language is saved with the profile', (tester) async {
    final profiles = FakeProfileRepository({visitorUser.uid: visitorProfile});
    await pumpApp(
      tester,
      savedLocale: 'en',
      signedInAs: visitorUser,
      profileRepository: profiles,
    );
    await tapText(tester, 'Profile');
    await tapText(tester, 'Language');
    await tapText(tester, 'العربية');
    expect(profiles.profileOf(visitorUser.uid)!.locale, 'ar');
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
