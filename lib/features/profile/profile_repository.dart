import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_user.dart';
import 'user_profile.dart';

/// Reads and writes `users/{uid}`. Screens use it through the providers in
/// profile_providers.dart; tests swap in a fake.
abstract interface class ProfileRepository {
  /// Emits the profile, or null while it doesn't exist yet.
  Stream<UserProfile?> watch(String uid);

  /// Creates the profile for a new account. Does nothing if it exists, so
  /// it's safe to call after every sign-in.
  Future<void> createIfMissing(
    AuthUser user, {
    required String locale,
    String? name,
  });

  /// Updates some fields. Null values clear the field.
  Future<void> update(String uid, Map<String, Object?> fields);
}

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => FirestoreProfileRepository(),
);

class FirestoreProfileRepository implements ProfileRepository {
  FirestoreProfileRepository({FirebaseFirestore? db})
    : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  DocumentReference<Map<String, Object?>> _doc(String uid) =>
      _db.collection('users').doc(uid);

  @override
  Stream<UserProfile?> watch(String uid) => _doc(uid).snapshots().map(
    (s) => s.exists ? UserProfile.fromFirestore(s.data()!) : null,
  );

  @override
  Future<void> createIfMissing(
    AuthUser user, {
    required String locale,
    String? name,
  }) async {
    final ref = _doc(user.uid);
    // A transaction, so two sign-in paths racing can't both create it.
    await _db.runTransaction((tx) async {
      final snapshot = await tx.get(ref);
      if (snapshot.exists) return;
      final profile = UserProfile(
        name: (name ?? user.fallbackName).trim(),
        email: user.email,
        method: user.method,
        locale: locale,
      );
      tx.set(ref, {
        ...profile.toFirestore(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }

  @override
  Future<void> update(String uid, Map<String, Object?> fields) =>
      _doc(uid).update(fields);
}
