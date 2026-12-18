/// Why a sign-in action failed, in terms the screens can translate.
enum AuthFailure {
  invalidCredentials,
  emailInUse,
  weakPassword,
  invalidEmail,
  userDisabled,
  network,
  tooManyRequests,

  /// Google sign-in isn't set up for this build (missing fingerprint or
  /// client ID). Shown so testers know it's configuration, not them.
  googleNotConfigured,
  unknown,
}

class AuthException implements Exception {
  const AuthException(this.failure);

  final AuthFailure failure;

  @override
  String toString() => 'AuthException(${failure.name})';
}

/// Maps a `FirebaseAuthException.code` to an [AuthFailure].
AuthFailure authFailureFromCode(String code) => switch (code) {
  'invalid-credential' ||
  'wrong-password' ||
  'user-not-found' ||
  'invalid-login-credentials' => AuthFailure.invalidCredentials,
  'email-already-in-use' ||
  'account-exists-with-different-credential' ||
  'credential-already-in-use' => AuthFailure.emailInUse,
  'weak-password' => AuthFailure.weakPassword,
  'invalid-email' || 'missing-email' => AuthFailure.invalidEmail,
  'user-disabled' => AuthFailure.userDisabled,
  'network-request-failed' => AuthFailure.network,
  'too-many-requests' => AuthFailure.tooManyRequests,
  _ => AuthFailure.unknown,
};
