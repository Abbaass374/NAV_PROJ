import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/locale_provider.dart';
import '../auth/auth_repository.dart';
import '../campus/campus_models.dart';
import 'profile_repository.dart';
import 'user_profile.dart';

/// The app language to save with a new profile: [chosen] (picked in the
/// app), else the phone's if it's Arabic, else English.
String profileLanguage(Locale? chosen) {
  final code =
      chosen?.languageCode ?? PlatformDispatcher.instance.locale.languageCode;
  return code == 'ar' ? 'ar' : 'en';
}

/// The signed-in user's profile document, live from Firestore.
///
/// - Signed out: emits null.
/// - Signed in but no profile yet (first sign-in): creates it, then emits it.
final profileDocProvider = StreamProvider<UserProfile?>((ref) {
  // Only the account switching should restart the stream, not every change
  // to it (name set after sign-up, email verified, ...).
  final uid = ref.watch(authStateProvider.select((a) => a.value?.uid));
  if (uid == null) return Stream.value(null);

  final repository = ref.watch(profileRepositoryProvider);
  return repository.watch(uid).asyncMap((profile) async {
    if (profile == null) {
      final user = ref.read(authStateProvider).value;
      if (user != null && user.uid == uid) {
        try {
          await repository.createIfMissing(
            user,
            locale: profileLanguage(ref.read(localeProvider)),
          );
        } on Object catch (e) {
          // The next snapshot (or the next launch) tries again.
          debugPrint('Creating the profile failed: $e');
        }
      }
    }
    return profile;
  });
});

/// The profile as the screens use it: always a value (empty while loading),
/// changed right away by the setters and saved to Firestore.
final profileProvider = NotifierProvider<ProfileController, UserProfile>(
  ProfileController.new,
);

class ProfileController extends Notifier<UserProfile> {
  @override
  UserProfile build() =>
      ref.watch(profileDocProvider).value ?? UserProfile.empty;

  /// Shows the change at once, then saves it. Throws if the save fails
  /// (for example, rejected by the security rules).
  Future<void> _save(UserProfile next, Map<String, Object?> fields) async {
    state = next;
    final uid = ref.read(authStateProvider).value?.uid;
    if (uid == null) return;
    await ref.read(profileRepositoryProvider).update(uid, fields);
  }

  Future<void> setName(String name) =>
      _save(state.copyWith(name: name.trim()), {'name': name.trim()});

  /// The "Complete your profile" answers, saved in one write.
  /// [phone] is already normalized (`+201…`).
  Future<void> setDetails({
    required String name,
    required String phone,
    required DateTime dateOfBirth,
  }) {
    final date = DateTime(
      dateOfBirth.year,
      dateOfBirth.month,
      dateOfBirth.day,
    );
    return _save(
      state.copyWith(name: name.trim(), phone: phone, dateOfBirth: date),
      {
        'name': name.trim(),
        'phone': phone,
        'dateOfBirth': formatIsoDate(date),
      },
    );
  }

  Future<void> setRole(UserRole role) =>
      _save(state.copyWith(role: role), {'role': role.name});

  /// Changing the faculty clears the major, which belongs to the old one.
  Future<void> setFaculty(String code) async {
    if (code == state.facultyCode) return;
    await _save(state.copyWith(facultyCode: code, clearMajor: true), {
      'facultyCode': code,
      'majorCode': null,
    });
  }

  Future<void> setMajor(String code) =>
      _save(state.copyWith(majorCode: code), {'majorCode': code});

  Future<void> setStudyYear(int year) =>
      _save(state.copyWith(studyYear: year), {'studyYear': year});

  Future<void> setLocale(String code) =>
      _save(state.copyWith(locale: code), {'locale': code});

  Future<void> completeOnboarding() => _save(
    state.copyWith(onboardingComplete: true),
    {'onboardingComplete': true},
  );
}
