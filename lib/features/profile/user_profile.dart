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
    this.phone,
    this.dateOfBirth,
    this.uniEmail,
    this.uniEmailVerified = false,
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

  /// Egyptian mobile, `+201xxxxxxxxx`.
  final String? phone;

  /// A calendar date (no time); stored as `YYYY-MM-DD`.
  final DateTime? dateOfBirth;

  /// The E-JUST address confirmed with an emailed code. Written only by the
  /// server (Cloud Functions), never by the app.
  final String? uniEmail;
  final bool uniEmailVerified;
  final bool onboardingComplete;

  /// Name, phone and date of birth are all filled in.
  bool get hasPersonalDetails =>
      name.trim().isNotEmpty && phone != null && dateOfBirth != null;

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
    String? phone,
    DateTime? dateOfBirth,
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
    phone: phone ?? this.phone,
    dateOfBirth: dateOfBirth ?? this.dateOfBirth,
    uniEmail: uniEmail,
    uniEmailVerified: uniEmailVerified,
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
    'phone': ?phone,
    'dateOfBirth': ?_dateOfBirthText,
    'uniEmail': ?uniEmail,
    if (uniEmailVerified) 'uniEmailVerified': true,
    'onboardingComplete': onboardingComplete,
  };

  String? get _dateOfBirthText {
    final d = dateOfBirth;
    return d == null ? null : formatIsoDate(d);
  }

  factory UserProfile.fromFirestore(Map<String, Object?> data) => UserProfile(
    name: data['name'] as String? ?? '',
    email: data['email'] as String? ?? '',
    method: SignInMethod.fromId(data['provider'] as String?),
    locale: data['locale'] == 'ar' ? 'ar' : 'en',
    role: UserRole.values.asNameMap()[data['role']],
    facultyCode: data['facultyCode'] as String?,
    majorCode: data['majorCode'] as String?,
    studyYear: (data['studyYear'] as num?)?.toInt(),
    phone: data['phone'] as String?,
    dateOfBirth: parseIsoDate(data['dateOfBirth'] as String?),
    uniEmail: data['uniEmail'] as String?,
    uniEmailVerified: data['uniEmailVerified'] as bool? ?? false,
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
      other.phone == phone &&
      other.dateOfBirth == dateOfBirth &&
      other.uniEmail == uniEmail &&
      other.uniEmailVerified == uniEmailVerified &&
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
    phone,
    dateOfBirth,
    uniEmail,
    uniEmailVerified,
    onboardingComplete,
  );
}

/// `YYYY-MM-DD` for a calendar date.
String formatIsoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

/// Reads `YYYY-MM-DD` as a local calendar date, or null if it isn't one.
DateTime? parseIsoDate(String? text) {
  final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(text ?? '');
  if (m == null) return null;
  final (y, mo, d) = (
    int.parse(m[1]!),
    int.parse(m[2]!),
    int.parse(m[3]!),
  );
  final date = DateTime(y, mo, d);
  // Rejects dates like 2001-02-30, which DateTime would roll over.
  if (date.year != y || date.month != mo || date.day != d) return null;
  return date;
}
