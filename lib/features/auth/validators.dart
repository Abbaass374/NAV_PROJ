/// Problems with what was typed into a sign-up or sign-in field.
enum FieldError {
  required,
  invalidEmail,
  passwordTooShort,
  passwordsDontMatch,
  tooLong,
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
