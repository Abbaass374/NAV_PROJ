import 'package:campus_nav/app/locale_provider.dart';
import 'package:campus_nav/features/auth/auth_repository.dart';
import 'package:campus_nav/features/auth/auth_user.dart';
import 'package:campus_nav/features/campus/campus_models.dart';
import 'package:campus_nav/features/profile/profile_providers.dart';
import 'package:campus_nav/features/profile/profile_repository.dart';
import 'package:campus_nav/features/profile/user_profile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes/fake_auth_repository.dart';
import 'fakes/fake_profile_repository.dart';

const _user = AuthUser(
  uid: 'u1',
  email: 'mo@ejust.edu.eg',
  displayName: 'Mo',
  method: SignInMethod.password,
);

Future<ProviderContainer> _container({
  AuthUser? signedInAs = _user,
  required FakeProfileRepository profiles,
}) async {
  SharedPreferences.setMockInitialValues({'locale': 'ar'});
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      authRepositoryProvider.overrideWithValue(
        FakeAuthRepository(signedInAs: signedInAs),
      ),
      profileRepositoryProvider.overrideWithValue(profiles),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

/// Waits until the profile stream has delivered a profile.
Future<UserProfile> _loaded(ProviderContainer c) async {
  final sub = c.listen(profileDocProvider, (_, _) {});
  addTearDown(sub.close);
  for (var i = 0; i < 50; i++) {
    final value = c.read(profileDocProvider).value;
    if (value != null) return value;
    await Future<void>.delayed(Duration.zero);
  }
  fail('profile never loaded');
}

void main() {
  group('UserProfile Firestore mapping', () {
    test('round-trips every field', () {
      final profile = UserProfile(
        name: 'Mo',
        email: 'mo@ejust.edu.eg',
        method: SignInMethod.google,
        locale: 'ar',
        role: UserRole.student,
        facultyCode: 'ENG',
        majorCode: 'CS',
        studyYear: 3,
        phone: '+201012345678',
        dateOfBirth: DateTime(2004, 5, 17),
        uniEmail: 'mo@ejust.edu.eg',
        uniEmailVerified: true,
        onboardingComplete: true,
      );
      expect(UserProfile.fromFirestore(profile.toFirestore()), profile);
      expect(profile.toFirestore()['dateOfBirth'], '2004-05-17');
    });

    test('dates are stored as YYYY-MM-DD and bad ones are ignored', () {
      expect(formatIsoDate(DateTime(987, 1, 2)), '0987-01-02');
      expect(parseIsoDate('2004-05-17'), DateTime(2004, 5, 17));
      expect(parseIsoDate('2001-02-30'), isNull);
      expect(parseIsoDate('17/05/2004'), isNull);
      expect(parseIsoDate(null), isNull);
    });

    test('unset answers are left out, not written as null', () {
      const profile = UserProfile(name: 'Mo', email: 'mo@ejust.edu.eg');
      expect(profile.toFirestore().keys, {
        'name',
        'email',
        'provider',
        'locale',
        'onboardingComplete',
      });
    });

    test('missing or unknown values read safely', () {
      final p = UserProfile.fromFirestore({'role': 'admin', 'locale': 'fr'});
      expect(p.role, isNull);
      expect(p.locale, 'en');
      expect(p.onboardingComplete, isFalse);
    });
  });

  group('profile providers', () {
    test('first sign-in creates the profile with the app language', () async {
      final profiles = FakeProfileRepository();
      final c = await _container(profiles: profiles);
      final profile = await _loaded(c);
      expect(profile.name, 'Mo');
      expect(profile.email, 'mo@ejust.edu.eg');
      expect(profile.locale, 'ar');
      expect(profile.onboardingComplete, isFalse);
    });

    test('signed out: no profile', () async {
      final c = await _container(
        signedInAs: null,
        profiles: FakeProfileRepository(),
      );
      final sub = c.listen(profileDocProvider, (_, _) {});
      addTearDown(sub.close);
      await Future<void>.delayed(Duration.zero);
      expect(c.read(profileDocProvider).value, isNull);
      expect(c.read(profileProvider), UserProfile.empty);
    });

    test('changing the faculty clears the major and saves both', () async {
      final profiles = FakeProfileRepository({
        'u1': const UserProfile(
          name: 'Mo',
          email: 'mo@ejust.edu.eg',
          facultyCode: 'ENG',
          majorCode: 'CS',
        ),
      });
      final c = await _container(profiles: profiles);
      await _loaded(c);
      final sub = c.listen(profileProvider, (_, _) {});
      addTearDown(sub.close);

      await c.read(profileProvider.notifier).setFaculty('SCI');
      expect(c.read(profileProvider).facultyCode, 'SCI');
      expect(c.read(profileProvider).majorCode, isNull);
      final (uid, fields) = profiles.updates.last;
      expect(uid, 'u1');
      expect(fields, {'facultyCode': 'SCI', 'majorCode': null});
      expect(profiles.profileOf('u1')!.majorCode, isNull);
    });

    test('profile details are saved in one write', () async {
      final profiles = FakeProfileRepository({
        'u1': const UserProfile(name: 'Mo', email: 'mo@ejust.edu.eg'),
      });
      final c = await _container(profiles: profiles);
      await _loaded(c);
      final sub = c.listen(profileProvider, (_, _) {});
      addTearDown(sub.close);

      await c
          .read(profileProvider.notifier)
          .setDetails(
            name: '  Mohamed Ahmed ',
            phone: '+201012345678',
            dateOfBirth: DateTime(2004, 5, 17, 13, 45),
          );
      expect(profiles.updates.last.$2, {
        'name': 'Mohamed Ahmed',
        'phone': '+201012345678',
        'dateOfBirth': '2004-05-17',
      });
      final saved = profiles.profileOf('u1')!;
      expect(saved.hasPersonalDetails, isTrue);
      expect(saved.dateOfBirth, DateTime(2004, 5, 17));
    });

    test('completing onboarding is saved', () async {
      final profiles = FakeProfileRepository({
        'u1': const UserProfile(name: 'Mo', email: 'mo@ejust.edu.eg'),
      });
      final c = await _container(profiles: profiles);
      await _loaded(c);
      final sub = c.listen(profileProvider, (_, _) {});
      addTearDown(sub.close);

      await c.read(profileProvider.notifier).setRole(UserRole.visitor);
      await c.read(profileProvider.notifier).completeOnboarding();
      expect(profiles.profileOf('u1')!.role, UserRole.visitor);
      expect(profiles.profileOf('u1')!.onboardingComplete, isTrue);
    });
  });
}
