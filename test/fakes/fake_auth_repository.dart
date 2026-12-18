import 'dart:async';

import 'package:campus_nav/features/auth/auth_failure.dart';
import 'package:campus_nav/features/auth/auth_repository.dart';
import 'package:campus_nav/features/auth/auth_user.dart';

/// In-memory [AuthRepository] for tests. Set [failWith] to make the next
/// sign-in or sign-up throw that failure.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({AuthUser? signedInAs}) : _user = signedInAs;

  AuthUser? _user;
  final _changes = StreamController<AuthUser?>.broadcast();

  AuthFailure? failWith;

  /// The account Google sign-in returns. Null means the person cancels.
  AuthUser? googleAccount = const AuthUser(
    uid: 'google-uid',
    email: 'mo@gmail.com',
    displayName: 'Mo Google',
    emailVerified: true,
    method: SignInMethod.google,
  );

  /// What reloadEmailVerified reports.
  bool emailVerifiedOnReload = false;

  final calls = <String>[];

  void _set(AuthUser? user) {
    _user = user;
    _changes.add(user);
  }

  void _maybeFail() {
    final failure = failWith;
    if (failure != null) {
      failWith = null;
      throw AuthException(failure);
    }
  }

  @override
  Stream<AuthUser?> authStateChanges() {
    StreamSubscription<AuthUser?>? sub;
    late final StreamController<AuthUser?> controller;
    controller = StreamController<AuthUser?>(
      onListen: () {
        controller.add(_user);
        sub = _changes.stream.listen(controller.add);
      },
      onCancel: () => sub?.cancel(),
    );
    return controller.stream;
  }

  @override
  AuthUser? get currentUser => _user;

  @override
  Future<bool> signInWithGoogle() async {
    calls.add('google');
    _maybeFail();
    final account = googleAccount;
    if (account == null) return false;
    _set(account);
    return true;
  }

  @override
  Future<void> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    calls.add('signUp:$email');
    _maybeFail();
    _set(
      AuthUser(
        uid: 'uid-$email',
        email: email.trim(),
        displayName: name.trim(),
        method: SignInMethod.password,
      ),
    );
  }

  @override
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    calls.add('signIn:$email');
    _maybeFail();
    _set(
      AuthUser(
        uid: 'uid-$email',
        email: email.trim(),
        method: SignInMethod.password,
      ),
    );
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    calls.add('reset:$email');
    _maybeFail();
  }

  @override
  Future<void> sendEmailVerification() async => calls.add('verify');

  @override
  Future<bool> reloadEmailVerified() async {
    calls.add('reload');
    final user = _user;
    if (user != null && emailVerifiedOnReload) {
      _set(
        AuthUser(
          uid: user.uid,
          email: user.email,
          displayName: user.displayName,
          emailVerified: true,
          method: user.method,
        ),
      );
    }
    return emailVerifiedOnReload;
  }

  @override
  Future<void> signOut() async {
    calls.add('signOut');
    _set(null);
  }
}
