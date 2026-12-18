import 'dart:async';

import 'package:campus_nav/features/auth/auth_user.dart';
import 'package:campus_nav/features/profile/profile_repository.dart';
import 'package:campus_nav/features/profile/user_profile.dart';

/// In-memory [ProfileRepository] for tests. Stores the same field maps the
/// Firestore one writes, so null-clearing behaves the same way.
class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository([Map<String, UserProfile> profiles = const {}]) {
    profiles.forEach((uid, p) => _docs[uid] = p.toFirestore());
  }

  final _docs = <String, Map<String, Object?>>{};
  final _changes = StreamController<String>.broadcast();

  /// Every update call, in order: (uid, fields).
  final updates = <(String, Map<String, Object?>)>[];

  UserProfile? profileOf(String uid) {
    final data = _docs[uid];
    return data == null ? null : UserProfile.fromFirestore(data);
  }

  /// Listens for changes from the moment it's subscribed and buffers them
  /// while paused, like a Firestore snapshot listener.
  @override
  Stream<UserProfile?> watch(String uid) {
    StreamSubscription<String>? sub;
    late final StreamController<UserProfile?> controller;
    controller = StreamController<UserProfile?>(
      onListen: () {
        controller.add(profileOf(uid));
        sub = _changes.stream
            .where((id) => id == uid)
            .listen((_) => controller.add(profileOf(uid)));
      },
      onCancel: () => sub?.cancel(),
    );
    return controller.stream;
  }

  @override
  Future<void> createIfMissing(
    AuthUser user, {
    required String locale,
    String? name,
  }) async {
    if (_docs.containsKey(user.uid)) return;
    _docs[user.uid] = UserProfile(
      name: (name ?? user.fallbackName).trim(),
      email: user.email,
      method: user.method,
      locale: locale,
    ).toFirestore();
    _changes.add(user.uid);
  }

  @override
  Future<void> update(String uid, Map<String, Object?> fields) async {
    updates.add((uid, fields));
    final doc = _docs[uid];
    if (doc == null) throw StateError('No profile for $uid');
    doc.addAll(fields);
    doc.removeWhere((_, v) => v == null);
    _changes.add(uid);
  }
}
