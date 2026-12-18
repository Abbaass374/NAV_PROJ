/// Problems with what was typed into a form field.
enum FieldError {
  required,
  invalidEmail,
  passwordTooShort,
  passwordsDontMatch,
  tooLong,
  invalidPhone,
  tooYoung,
  invalidDateOfBirth,
  notUniversityEmail,
}

const minPasswordLength = 8;
const maxNameLength = 100;

final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

FieldError? validateName(String value) {
  final name = value.trim();
  if (name.isEmpty) return FieldError.required;
  if (name.length > maxNameLength) return FieldError.tooLong;
  return null;
}

FieldError? validateEmail(String value) {
  final email = value.trim();
  if (email.isEmpty) return FieldError.required;
  if (!_emailPattern.hasMatch(email)) return FieldError.invalidEmail;
  return null;
}

/// For new passwords (sign-up).
FieldError? validateNewPassword(String value) {
  if (value.isEmpty) return FieldError.required;
  if (value.length < minPasswordLength) return FieldError.passwordTooShort;
  return null;
}

/// For signing in: only checks that something was typed, so older accounts
/// with shorter passwords can still sign in.
FieldError? validateExistingPassword(String value) =>
    value.isEmpty ? FieldError.required : null;

FieldError? validateConfirmPassword(String password, String confirm) {
  if (confirm.isEmpty) return FieldError.required;
  if (confirm != password) return FieldError.passwordsDontMatch;
  return null;
}

/// Egyptian mobile numbers: 010, 011, 012 or 015, then 8 digits.
final _egyptianMobile = RegExp(r'^01[0125]\d{8}$');

/// Turns what was typed into `+201xxxxxxxxx`, or null if it isn't an
/// Egyptian mobile number. Accepts `01…`, `+201…`, `00201…` and `201…`,
/// with spaces, dashes or brackets, in Western or Arabic digits.
String? normalizeEgyptianMobile(String input) {
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    if (rune >= 0x30 && rune <= 0x39) {
      buffer.writeCharCode(rune);
    } else if (rune >= 0x0660 && rune <= 0x0669) {
      buffer.writeCharCode(rune - 0x0660 + 0x30); // ٠-٩
    } else if (rune >= 0x06F0 && rune <= 0x06F9) {
      buffer.writeCharCode(rune - 0x06F0 + 0x30); // ۰-۹
    } else if (rune == 0x2B /* + */) {
      if (buffer.isNotEmpty) return null;
      buffer.write('+');
    } else if (!' -()\u00A0'.contains(String.fromCharCode(rune))) {
      return null;
    }
  }
  var digits = buffer.toString();
  if (digits.startsWith('+20')) {
    digits = '0${digits.substring(3)}';
  } else if (digits.startsWith('0020')) {
    digits = '0${digits.substring(4)}';
  } else if (digits.startsWith('20') && digits.length == 12) {
    digits = '0${digits.substring(2)}';
  }
  if (!_egyptianMobile.hasMatch(digits)) return null;
  return '+20${digits.substring(1)}';
}

FieldError? validatePhone(String value) {
  if (value.trim().isEmpty) return FieldError.required;
  return normalizeEgyptianMobile(value) == null
      ? FieldError.invalidPhone
      : null;
}

const minAge = 15;
const maxAge = 100;

/// Full years between [dateOfBirth] and [today].
int ageOn(DateTime dateOfBirth, DateTime today) {
  var age = today.year - dateOfBirth.year;
  final hadBirthday =
      today.month > dateOfBirth.month ||
      (today.month == dateOfBirth.month && today.day >= dateOfBirth.day);
  if (!hadBirthday) age--;
  return age;
}

FieldError? validateDateOfBirth(DateTime? dateOfBirth, {DateTime? today}) {
  if (dateOfBirth == null) return FieldError.required;
  final age = ageOn(dateOfBirth, today ?? DateTime.now());
  if (age < 0 || age > maxAge) return FieldError.invalidDateOfBirth;
  if (age < minAge) return FieldError.tooYoung;
  return null;
}

/// E-JUST addresses: `name@ejust.edu.eg`, or a subdomain of it
/// (`name@students.ejust.edu.eg`). The server checks the same rule.
bool isUniversityEmail(String email) {
  final value = email.trim().toLowerCase();
  if (!_emailPattern.hasMatch(value)) return false;
  final domain = value.substring(value.lastIndexOf('@') + 1);
  return domain == universityDomain || domain.endsWith('.$universityDomain');
}

const universityDomain = 'ejust.edu.eg';

FieldError? validateUniversityEmail(String value) {
  final error = validateEmail(value);
  if (error != null) return error;
  return isUniversityEmail(value) ? null : FieldError.notUniversityEmail;
}
