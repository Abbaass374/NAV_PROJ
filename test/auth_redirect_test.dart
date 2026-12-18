import 'package:campus_nav/app/auth_redirect.dart';
import 'package:campus_nav/features/auth/auth_user.dart';
import 'package:campus_nav/features/campus/campus_models.dart';
import 'package:campus_nav/features/profile/user_profile.dart';
import 'package:flutter_test/flutter_test.dart';

const _emailUser = AuthUser(
  uid: 'u1',
  email: 'mo@ejust.edu.eg',
  method: SignInMethod.password,
);
const _googleUser = AuthUser(
  uid: 'u2',
  email: 'mo@gmail.com',
  method: SignInMethod.google,
);

const _new = UserProfile(name: 'Mo', email: 'mo@ejust.edu.eg');
const _onboarded = UserProfile(
  name: 'Mo',
  email: 'mo@ejust.edu.eg',
  role: UserRole.visitor,
  onboardingComplete: true,
);

String? _go(
  String location, {
  bool loading = false,
  AuthUser? user,
  UserProfile? profile,
}) => authRedirect(
  loading: loading,
  user: user,
  profile: profile,
  location: location,
);

void main() {
  group('while the sign-in state is loading', () {
    test('shows the splash', () {
      expect(_go('/home', loading: true), '/splash');
      expect(_go('/welcome', loading: true), '/splash');
    });
    test('stays on the splash', () {
      expect(_go('/splash', loading: true), isNull);
    });
  });

  group('signed out', () {
    test('may stay on welcome, sign-up and sign-in', () {
      for (final path in ['/welcome', '/sign-up', '/sign-in']) {
        expect(_go(path), isNull, reason: path);
      }
    });
    test('anything else goes to welcome', () {
      for (final path in [
        '/splash',
        '/home',
        '/onboarding/role',
        '/place/LIB',
      ]) {
        expect(_go(path), '/welcome', reason: path);
      }
    });
  });

  group('signed in, profile not loaded yet', () {
    test('waits on the splash', () {
      expect(_go('/welcome', user: _emailUser), '/splash');
      expect(_go('/splash', user: _emailUser), isNull);
    });
  });

  group('signed in, onboarding not finished', () {
    test('goes to the role step first', () {
      expect(
        _go('/welcome', user: _emailUser, profile: _new),
        '/onboarding/role',
      );
      expect(_go('/home', user: _emailUser, profile: _new), '/onboarding/role');
    });

    test('resumes at the academic step once the role is chosen', () {
      final student = _new.copyWith(role: UserRole.student);
      expect(
        _go('/splash', user: _emailUser, profile: student),
        '/onboarding/academic',
      );
    });

    test('resumes at the email step for email accounts', () {
      final ready = _new.copyWith(
        role: UserRole.staff,
        facultyCode: 'ENG',
        majorCode: 'CS',
      );
      expect(
        _go('/splash', user: _emailUser, profile: ready),
        '/onboarding/email',
      );
    });

    test('Google accounts skip the email step', () {
      final ready = _new.copyWith(
        role: UserRole.student,
        facultyCode: 'ENG',
        majorCode: 'CS',
      );
      expect(
        _go('/splash', user: _googleUser, profile: ready),
        '/onboarding/academic',
      );
    });

    test('a visitor whose finish did not save redoes the role step', () {
      final visitor = _new.copyWith(role: UserRole.visitor);
      expect(
        _go('/home', user: _emailUser, profile: visitor),
        '/onboarding/role',
      );
    });

    test('may move between onboarding steps', () {
      expect(
        _go('/onboarding/academic', user: _emailUser, profile: _new),
        isNull,
      );
      expect(_go('/onboarding/email', user: _emailUser, profile: _new), isNull);
    });
  });

  group('signed in and onboarded', () {
    test('splash, signed-out pages and onboarding go home', () {
      for (final path in [
        '/splash',
        '/welcome',
        '/sign-in',
        '/sign-up',
        '/onboarding/role',
      ]) {
        expect(
          _go(path, user: _emailUser, profile: _onboarded),
          '/home',
          reason: path,
        );
      }
    });

    test('everything else stays', () {
      for (final path in ['/home', '/search', '/place/LIB', '/settings']) {
        expect(
          _go(path, user: _emailUser, profile: _onboarded),
          isNull,
          reason: path,
        );
      }
    });
  });
}
