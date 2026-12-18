import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Why sending or checking a university email code didn't work.
enum UniEmailFailure {
  /// Not an @ejust.edu.eg address.
  notUniversityEmail,

  /// Another account has already verified this address.
  emailTaken,

  /// Already verified on this account: nothing to do.
  alreadyVerified,

  /// Verify was called without a code having been sent.
  noCode,
  wrongCode,
  codeExpired,
  tooManyTries,

  /// A code was sent less than 30 seconds ago.
  tooSoon,

  /// Ten codes sent today.
  dailyLimit,

  /// The functions aren't deployed yet, or the email couldn't be sent.
  unavailable,
  network,
  unknown,
}

class UniEmailException implements Exception {
  const UniEmailException(
    this.failure, {
    this.triesLeft,
    this.retryAfterSeconds,
  });

  final UniEmailFailure failure;

  /// With [UniEmailFailure.wrongCode].
  final int? triesLeft;

  /// With [UniEmailFailure.tooSoon].
  final int? retryAfterSeconds;

  @override
  String toString() => 'UniEmailException($failure)';
}

/// Sends and checks the one-time code that proves an E-JUST address.
/// The server (functions/src/index.ts) makes, emails and checks the code,
/// then marks the profile verified; the app never sees the code.
abstract interface class UniEmailRepository {
  /// Emails a 6-digit code to [email]. Throws [UniEmailException].
  Future<void> sendCode(String email);

  /// Checks [code]. On success the server sets `uniEmail` and
  /// `uniEmailVerified` on the profile, which then updates by itself.
  /// Throws [UniEmailException].
  Future<void> verifyCode(String code);
}

final uniEmailRepositoryProvider = Provider<UniEmailRepository>(
  (ref) => FunctionsUniEmailRepository(),
);

/// Where the functions run; must match `region` in functions/src/index.ts.
const functionsRegion = 'europe-west1';

class FunctionsUniEmailRepository implements UniEmailRepository {
  FunctionsUniEmailRepository({FirebaseFunctions? functions})
    : _given = functions;

  final FirebaseFunctions? _given;
  late final FirebaseFunctions _functions =
      _given ?? FirebaseFunctions.instanceFor(region: functionsRegion);

  @override
  Future<void> sendCode(String email) =>
      _call('sendUniEmailCode', {'email': email.trim().toLowerCase()});

  @override
  Future<void> verifyCode(String code) =>
      _call('verifyUniEmailCode', {'code': code.trim()});

  Future<void> _call(String name, Map<String, Object?> data) async {
    try {
      await _functions.httpsCallable(name).call<Object?>(data);
    } on FirebaseFunctionsException catch (e) {
      throw uniEmailExceptionFrom(e.code, e.details);
    }
  }
}

/// Reads a function error: the server puts `{reason, triesLeft?,
/// retryAfterSeconds?}` in the details; without a reason, the error code
/// says whether it was the connection or the server.
UniEmailException uniEmailExceptionFrom(String code, Object? details) {
  final map = details is Map ? details : const {};
  final reason = UniEmailFailure.values.asNameMap()[map['reason']];
  int? number(String key) => (map[key] as num?)?.toInt();
  if (reason != null) {
    return UniEmailException(
      reason,
      triesLeft: number('triesLeft'),
      retryAfterSeconds: number('retryAfterSeconds'),
    );
  }
  return UniEmailException(switch (code) {
    'unavailable' || 'deadline-exceeded' => UniEmailFailure.network,
    'not-found' || 'unimplemented' || 'internal' => UniEmailFailure.unavailable,
    _ => UniEmailFailure.unknown,
  });
}
