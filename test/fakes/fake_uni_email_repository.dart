import 'package:campus_nav/features/profile/uni_email_repository.dart';

/// Stands in for the Cloud Functions in tests: the right code is
/// [correctCode]; on success it calls [onVerified], which tests use to mark
/// the profile verified the way the server would.
class FakeUniEmailRepository implements UniEmailRepository {
  FakeUniEmailRepository({this.onVerified});

  final Future<void> Function(String email)? onVerified;

  String correctCode = '123456';

  /// Makes the next sendCode fail with this.
  UniEmailFailure? sendFailure;

  /// Every call, in order: `send:<email>` or `verify:<code>`.
  final calls = <String>[];

  String? _sentTo;
  int _triesLeft = 5;

  @override
  Future<void> sendCode(String email) async {
    calls.add('send:$email');
    final failure = sendFailure;
    if (failure != null) throw UniEmailException(failure);
    _sentTo = email;
    _triesLeft = 5;
  }

  @override
  Future<void> verifyCode(String code) async {
    calls.add('verify:$code');
    final email = _sentTo;
    if (email == null) throw const UniEmailException(UniEmailFailure.noCode);
    if (code != correctCode) {
      _triesLeft--;
      throw UniEmailException(
        _triesLeft > 0
            ? UniEmailFailure.wrongCode
            : UniEmailFailure.tooManyTries,
        triesLeft: _triesLeft,
      );
    }
    _sentTo = null;
    await onVerified?.call(email);
  }
}
