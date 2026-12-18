import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'auth_failure.dart';
import 'auth_user.dart';

/// Signing in and out. Screens talk to this, never to Firebase directly, so
/// tests can swap in a fake.
///
/// Every method throws [AuthException] on failure.
abstract interface class AuthRepository {
  /// Emits the current account, and again whenever it signs in, signs out
  /// or its details change.
  Stream<AuthUser?> authStateChanges();

  AuthUser? get currentUser;

  /// Returns false if the person closed the Google sheet without choosing
  /// an account.
  Future<bool> signInWithGoogle();

  /// Creates the account, sets its name and sends the verification email.
  Future<void> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  });

  Future<void> signInWithEmail({
    required String email,
    required String password,
  });

  Future<void> sendPasswordReset(String email);

  Future<void> sendEmailVerification();

  /// Asks Firebase again whether the email has been verified (after the
  /// person tapped the link in the email).
  Future<bool> reloadEmailVerified();

  Future<void> signOut();
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => FirebaseAuthRepository(),
);

/// The signed-in account; `null` when signed out.
final authStateProvider = StreamProvider<AuthUser?>(
  (ref) => ref.watch(authRepositoryProvider).authStateChanges(),
);

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({FirebaseAuth? auth, GoogleSignIn? google})
    : _auth = auth ?? FirebaseAuth.instance,
      _google = google ?? GoogleSignIn.instance;

  final FirebaseAuth _auth;
  final GoogleSignIn _google;

  static AuthUser? _toAuthUser(User? user) {
    if (user == null) return null;
    final viaGoogle = user.providerData.any(
      (p) => p.providerId == 'google.com',
    );
    return AuthUser(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
      emailVerified: user.emailVerified,
      method: viaGoogle ? SignInMethod.google : SignInMethod.password,
    );
  }

  /// Runs a Firebase call and turns its errors into [AuthException].
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseAuthException catch (e) {
      throw AuthException(authFailureFromCode(e.code));
    }
  }

  @override
  Stream<AuthUser?> authStateChanges() => _auth.userChanges().map(_toAuthUser);

  @override
  AuthUser? get currentUser => _toAuthUser(_auth.currentUser);

  @override
  Future<bool> signInWithGoogle() async {
    final GoogleSignInAccount account;
    try {
      account = await _google.authenticate();
    } on GoogleSignInException catch (e) {
      switch (e.code) {
        case GoogleSignInExceptionCode.canceled:
        case GoogleSignInExceptionCode.interrupted:
          return false;
        case GoogleSignInExceptionCode.clientConfigurationError:
        case GoogleSignInExceptionCode.providerConfigurationError:
          throw const AuthException(AuthFailure.googleNotConfigured);
        default:
          throw const AuthException(AuthFailure.unknown);
      }
    }
    final idToken = account.authentication.idToken;
    if (idToken == null) throw const AuthException(AuthFailure.unknown);
    await _guard(
      () => _auth.signInWithCredential(
        GoogleAuthProvider.credential(idToken: idToken),
      ),
    );
    return true;
  }

  @override
  Future<void> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  }) => _guard(() async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user!;
    await user.updateDisplayName(name.trim());
    await user.sendEmailVerification();
  });

  @override
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) => _guard(
    () => _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    ),
  );

  @override
  Future<void> sendPasswordReset(String email) =>
      _guard(() => _auth.sendPasswordResetEmail(email: email.trim()));

  @override
  Future<void> sendEmailVerification() => _guard(() async {
    await _auth.currentUser?.sendEmailVerification();
  });

  @override
  Future<bool> reloadEmailVerified() => _guard(() async {
    await _auth.currentUser?.reload();
    return _auth.currentUser?.emailVerified ?? false;
  });

  @override
  Future<void> signOut() async {
    // Signing out of Google too means the account picker shows next time.
    try {
      await _google.signOut();
    } on Object {
      // Not signed in with Google; nothing to do.
    }
    await _auth.signOut();
  }
}
