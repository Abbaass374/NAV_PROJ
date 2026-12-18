import 'package:flutter/foundation.dart';

/// How the account signs in. Stored in the profile as `provider`.
enum SignInMethod {
  google('google'),
  password('password');

  const SignInMethod(this.id);

  /// The value saved in Firestore.
  final String id;

  static SignInMethod fromId(String? id) => id == google.id ? google : password;
}

/// The signed-in account, as the app sees it. Keeps Firebase types out of
/// screens and tests.
@immutable
class AuthUser {
  const AuthUser({
    required this.uid,
    required this.email,
    required this.method,
    this.displayName,
    this.emailVerified = false,
  });

  final String uid;
  final String email;
  final String? displayName;
  final bool emailVerified;
  final SignInMethod method;

  /// The name to show when the account has none (email accounts before
  /// the profile is saved): the part of the email before the @.
  String get fallbackName {
    final name = displayName?.trim() ?? '';
    if (name.isNotEmpty) return name;
    final at = email.indexOf('@');
    return at > 0 ? email.substring(0, at) : email;
  }

  @override
  bool operator ==(Object other) =>
      other is AuthUser &&
      other.uid == uid &&
      other.email == email &&
      other.displayName == displayName &&
      other.emailVerified == emailVerified &&
      other.method == method;

  @override
  int get hashCode =>
      Object.hash(uid, email, displayName, emailVerified, method);
}
