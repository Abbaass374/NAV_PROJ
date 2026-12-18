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
final _withDetails = _new.copyWith(
  phone: '+201012345678',
  dateOfBirth: DateTime(2004, 5, 17),
);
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

    test('then the profile details, for every role', () {
      for (final role in UserRole.values) {
        expect(
          _go('/splash', user: _googleUser, profile: _new.copyWith(role: role)),
          '/onboarding/profile',
          reason: role.name,
        );
      }
    });

    test('a visitor whose finish did not save redoes the details step', () {
      final visitor = _withDetails.copyWith(role: UserRole.visitor);
      expect(
        _go('/home', user: _emailUser, profile: visitor),
        '/onboarding/profile',
      );
    });

    test('students and staff then pick their faculty and major', () {
      final student = _withDetails.copyWith(role: UserRole.student);
      expect(
        _go('/splash', user: _emailUser, profile: student),
        '/onboarding/academic',
      );
    });

    test('and end at the university email, Google or not', () {
      final ready = _withDetails.copyWith(
        role: UserRole.staff,
        facultyCode: 'ENG',
        majorCode: 'CS',
      );
      for (final user in [_emailUser, _googleUser]) {
        expect(
          _go('/splash', user: user, profile: ready),
          '/onboarding/uni-email',
          reason: user.method.id,
        );
      }
    });

    test('may move between onboarding steps', () {
      expect(
        _go('/onboarding/academic', user: _emailUser, profile: _new),
        isNull,
      );
      expect(
        _go('/onboarding/uni-email', user: _emailUser, profile: _new),
        isNull,
      );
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
        '/onboarding/profile',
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
