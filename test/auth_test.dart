import 'package:campus_nav/features/auth/auth_failure.dart';
import 'package:campus_nav/features/auth/auth_user.dart';
import 'package:campus_nav/features/auth/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('authFailureFromCode', () {
    test('wrong email or password all read as invalid credentials', () {
      for (final code in [
        'invalid-credential',
        'wrong-password',
        'user-not-found',
        'invalid-login-credentials',
      ]) {
        expect(
          authFailureFromCode(code),
          AuthFailure.invalidCredentials,
          reason: code,
        );
      }
    });

    test('maps the other known codes', () {
      expect(
        authFailureFromCode('email-already-in-use'),
        AuthFailure.emailInUse,
      );
      expect(
        authFailureFromCode('account-exists-with-different-credential'),
        AuthFailure.emailInUse,
      );
      expect(authFailureFromCode('weak-password'), AuthFailure.weakPassword);
      expect(authFailureFromCode('invalid-email'), AuthFailure.invalidEmail);
      expect(authFailureFromCode('user-disabled'), AuthFailure.userDisabled);
      expect(
        authFailureFromCode('network-request-failed'),
        AuthFailure.network,
      );
      expect(
        authFailureFromCode('too-many-requests'),
        AuthFailure.tooManyRequests,
      );
    });

    test('anything else is unknown', () {
      expect(authFailureFromCode('internal-error'), AuthFailure.unknown);
      expect(authFailureFromCode(''), AuthFailure.unknown);
    });
  });

  group('validators', () {
    test('name', () {
      expect(validateName(''), FieldError.required);
      expect(validateName('   '), FieldError.required);
      expect(validateName('Mohamed'), isNull);
      expect(validateName('x' * 101), FieldError.tooLong);
    });

    test('email', () {
      expect(validateEmail(''), FieldError.required);
      expect(validateEmail('student'), FieldError.invalidEmail);
      expect(validateEmail('student@ejust'), FieldError.invalidEmail);
      expect(validateEmail('a b@ejust.edu.eg'), FieldError.invalidEmail);
      expect(validateEmail(' student@ejust.edu.eg '), isNull);
    });

    test('new password needs 8 characters', () {
      expect(validateNewPassword(''), FieldError.required);
      expect(validateNewPassword('1234567'), FieldError.passwordTooShort);
      expect(validateNewPassword('12345678'), isNull);
    });

    test('existing password only needs to be filled in', () {
      expect(validateExistingPassword(''), FieldError.required);
      expect(validateExistingPassword('123'), isNull);
    });

    test('confirm password must match', () {
      expect(validateConfirmPassword('secret123', ''), FieldError.required);
      expect(
        validateConfirmPassword('secret123', 'secret124'),
        FieldError.passwordsDontMatch,
      );
      expect(validateConfirmPassword('secret123', 'secret123'), isNull);
    });
  });

  group('AuthUser', () {
    test('fallback name is the display name, else the part before @', () {
      const named = AuthUser(
        uid: '1',
        email: 'mo@ejust.edu.eg',
        displayName: 'Mohamed Ahmed',
        method: SignInMethod.google,
      );
      const unnamed = AuthUser(
        uid: '2',
        email: 'mo@ejust.edu.eg',
        method: SignInMethod.password,
      );
      expect(named.fallbackName, 'Mohamed Ahmed');
      expect(unnamed.fallbackName, 'mo');
    });

    test('sign-in method round-trips through its Firestore id', () {
      for (final m in SignInMethod.values) {
        expect(SignInMethod.fromId(m.id), m);
      }
    });
  });
}
