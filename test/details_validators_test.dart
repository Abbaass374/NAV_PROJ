import 'package:campus_nav/features/auth/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('normalizeEgyptianMobile', () {
    test('accepts the usual ways of writing a number', () {
      for (final input in [
        '01012345678',
        '010 1234 5678',
        '010-1234-5678',
        '+201012345678',
        '+20 10 1234 5678',
        '00201012345678',
        '201012345678',
        '(010) 1234 5678',
        '٠١٠١٢٣٤٥٦٧٨', // Arabic digits
      ]) {
        expect(normalizeEgyptianMobile(input), '+201012345678', reason: input);
      }
    });

    test('accepts the four mobile prefixes', () {
      for (final prefix in ['010', '011', '012', '015']) {
        expect(normalizeEgyptianMobile('${prefix}12345678'), isNotNull);
      }
    });

    test('rejects landlines, wrong lengths and other text', () {
      for (final input in [
        '',
        '01312345678', // no 013 network
        '0101234567', // too short
        '010123456789', // too long
        '0223456789', // Cairo landline
        '+441012345678', // another country
        '0101234567x',
        '010+12345678',
      ]) {
        expect(normalizeEgyptianMobile(input), isNull, reason: input);
      }
    });

    test('validatePhone explains what is wrong', () {
      expect(validatePhone('  '), FieldError.required);
      expect(validatePhone('12345'), FieldError.invalidPhone);
      expect(validatePhone('010 1234 5678'), isNull);
    });
  });

  group('date of birth', () {
    final today = DateTime(2026, 12, 18);

    test('age counts whole years, birthday included', () {
      expect(ageOn(DateTime(2004, 12, 18), today), 22);
      expect(ageOn(DateTime(2004, 12, 19), today), 21);
      expect(ageOn(DateTime(2005, 1, 1), today), 21);
    });

    test('must be between 15 and 100 years ago', () {
      expect(validateDateOfBirth(null, today: today), FieldError.required);
      expect(validateDateOfBirth(DateTime(2011, 12, 18), today: today), isNull);
      expect(
        validateDateOfBirth(DateTime(2011, 12, 19), today: today),
        FieldError.tooYoung,
      );
      expect(validateDateOfBirth(DateTime(1926, 12, 18), today: today), isNull);
      expect(
        validateDateOfBirth(DateTime(1925, 12, 17), today: today),
        FieldError.invalidDateOfBirth,
      );
      expect(
        validateDateOfBirth(DateTime(2027, 1, 1), today: today),
        FieldError.invalidDateOfBirth,
      );
    });
  });

  group('university email', () {
    test('E-JUST addresses and their subdomains pass', () {
      expect(isUniversityEmail('mohamed.ahmed@ejust.edu.eg'), isTrue);
      expect(isUniversityEmail(' Mo@EJUST.edu.eg '), isTrue);
      expect(isUniversityEmail('mo@students.ejust.edu.eg'), isTrue);
    });

    test('lookalikes and other domains fail', () {
      expect(isUniversityEmail('mo@gmail.com'), isFalse);
      expect(isUniversityEmail('mo@notejust.edu.eg'), isFalse);
      expect(isUniversityEmail('mo@ejust.edu.eg.evil.com'), isFalse);
      expect(isUniversityEmail('ejust.edu.eg'), isFalse);
    });

    test('validateUniversityEmail explains what is wrong', () {
      expect(validateUniversityEmail(''), FieldError.required);
      expect(validateUniversityEmail('mo@'), FieldError.invalidEmail);
      expect(
        validateUniversityEmail('mo@gmail.com'),
        FieldError.notUniversityEmail,
      );
      expect(validateUniversityEmail('mo@ejust.edu.eg'), isNull);
    });
  });
}
