import 'package:campus_nav/features/profile/uni_email_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('uniEmailExceptionFrom', () {
    test('uses the reason the server gives, with its numbers', () {
      final e = uniEmailExceptionFrom('invalid-argument', {
        'reason': 'wrongCode',
        'triesLeft': 3,
      });
      expect(e.failure, UniEmailFailure.wrongCode);
      expect(e.triesLeft, 3);

      final wait = uniEmailExceptionFrom('resource-exhausted', {
        'reason': 'tooSoon',
        'retryAfterSeconds': 12,
      });
      expect(wait.failure, UniEmailFailure.tooSoon);
      expect(wait.retryAfterSeconds, 12);
    });

    test('every server reason has a matching failure', () {
      // Keep in step with Reason in functions/src/logic.ts.
      for (final reason in [
        'notUniversityEmail',
        'emailTaken',
        'alreadyVerified',
        'noCode',
        'wrongCode',
        'codeExpired',
        'tooManyTries',
        'tooSoon',
        'dailyLimit',
        'unavailable',
      ]) {
        expect(
          uniEmailExceptionFrom('failed-precondition', {
            'reason': reason,
          }).failure.name,
          reason,
        );
      }
    });

    test('without a reason, the error code decides', () {
      UniEmailFailure from(String code) =>
          uniEmailExceptionFrom(code, null).failure;
      expect(from('unavailable'), UniEmailFailure.network);
      expect(from('deadline-exceeded'), UniEmailFailure.network);
      // Not deployed yet, or crashed.
      expect(from('not-found'), UniEmailFailure.unavailable);
      expect(from('internal'), UniEmailFailure.unavailable);
      expect(from('permission-denied'), UniEmailFailure.unknown);
      expect(
        uniEmailExceptionFrom('internal', {'reason': 'nonsense'}).failure,
        UniEmailFailure.unavailable,
      );
    });
  });
}
