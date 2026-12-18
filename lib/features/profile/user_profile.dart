import 'package:flutter/foundation.dart';

import '../auth/auth_user.dart';
import '../campus/campus_models.dart';

/// The signed-in user's profile and onboarding answers, stored in
/// Firestore at `users/{uid}`. `createdAt` is added by the repository.
@immutable
class UserProfile {
  const UserProfile({
    required this.name,
    required this.email,
    this.method = SignInMethod.password,
    this.locale = 'en',
    this.role,
    this.facultyCode,
    this.majorCode,
    this.studyYear,
    this.onboardingComplete = false,
  });

  /// Placeholder while the profile is loading or when signed out.
  static const empty = UserProfile(name: '', email: '');

  final String name;
  final String email;
  final SignInMethod method;

  /// 'en' or 'ar'.
  final String locale;
  final UserRole? role;
  final String? facultyCode;
  final String? majorCode;
  final int? studyYear;
  final bool onboardingComplete;

  String get initials => name
      .split(' ')
      .where((p) => p.isNotEmpty)
      .take(2)
      .map((p) => p[0].toUpperCase())
      .join();

  UserProfile copyWith({
    String? name,
    String? locale,
    UserRole? role,
    String? facultyCode,
    String? majorCode,
    bool clearMajor = false,
    int? studyYear,
    bool? onboardingComplete,
  }) => UserProfile(
    name: name ?? this.name,
    email: email,
    method: method,
    locale: locale ?? this.locale,
    role: role ?? this.role,
    facultyCode: facultyCode ?? this.facultyCode,
    majorCode: clearMajor ? null : (majorCode ?? this.majorCode),
    studyYear: studyYear ?? this.studyYear,
    onboardingComplete: onboardingComplete ?? this.onboardingComplete,
  );

  /// Fields as stored in Firestore (without `createdAt`). Unset answers are
  /// left out rather than written as null.
  Map<String, Object?> toFirestore() => {
    'name': name,
    'email': email,
    'provider': method.id,
    'locale': locale,
    'role': ?role?.name,
    'facultyCode': ?facultyCode,
    'majorCode': ?majorCode,
    'studyYear': ?studyYear,
    'onboardingComplete': onboardingComplete,
  };

  factory UserProfile.fromFirestore(Map<String, Object?> data) => UserProfile(
    name: data['name'] as String? ?? '',
    email: data['email'] as String? ?? '',
    method: SignInMethod.fromId(data['provider'] as String?),
    locale: data['locale'] == 'ar' ? 'ar' : 'en',
    role: UserRole.values.asNameMap()[data['role']],
    facultyCode: data['facultyCode'] as String?,
    majorCode: data['majorCode'] as String?,
    studyYear: (data['studyYear'] as num?)?.toInt(),
    onboardingComplete: data['onboardingComplete'] as bool? ?? false,
  );

  @override
  bool operator ==(Object other) =>
      other is UserProfile &&
      other.name == name &&
      other.email == email &&
      other.method == method &&
      other.locale == locale &&
      other.role == role &&
      other.facultyCode == facultyCode &&
      other.majorCode == majorCode &&
      other.studyYear == studyYear &&
      other.onboardingComplete == onboardingComplete;

  @override
  int get hashCode => Object.hash(
    name,
    email,
    method,
    locale,
    role,
    facultyCode,
    majorCode,
    studyYear,
    onboardingComplete,
  );
}
