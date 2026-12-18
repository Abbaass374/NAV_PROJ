import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/arabic_normalize.dart';
import 'campus_data.dart';
import 'campus_models.dart';

final placesProvider = Provider<List<Place>>((ref) => CampusData.places);

final placeProvider = Provider.family<Place?, String>((ref, code) {
  for (final p in ref.watch(placesProvider)) {
    if (p.code == code) return p;
  }
  return null;
});

/// Searches English and Arabic names together, so "المكتبة" and "library"
/// both find the Main Library.
List<Place> searchPlaces(List<Place> places, String query) {
  final q = normalizeForSearch(query);
  if (q.isEmpty) return places;
  return places.where((p) {
    final haystack = normalizeForSearch(
      '${p.name.en} ${p.name.ar} ${p.category.label.en} ${p.category.label.ar}',
    );
    return q.split(' ').every(haystack.contains);
  }).toList();
}

/// The signed-in user's visits, newest first. In-memory demo data until the
/// Firestore `visits_repository` exists.
final visitsProvider = NotifierProvider<VisitsController, List<Visit>>(
  VisitsController.new,
);

class VisitsController extends Notifier<List<Visit>> {
  @override
  List<Visit> build() {
    final now = DateTime.now();
    DateTime at(int daysAgo, int hour, int minute) {
      final d = now.subtract(Duration(days: daysAgo));
      return DateTime(d.year, d.month, d.day, hour, minute);
    }

    return [
      Visit(
        id: 'v1',
        placeCode: 'LIB',
        visitedAt: at(0, 9, 41),
        verified: true,
        entranceCode: 'LIB-N',
      ),
      Visit(id: 'v2', placeCode: 'SSV', visitedAt: at(1, 11, 23)),
      Visit(id: 'v3', placeCode: 'SCI', visitedAt: at(7, 14, 14)),
      Visit(id: 'v4', placeCode: 'LIB', visitedAt: at(10, 10, 20)),
      Visit(id: 'v5', placeCode: 'CAF', visitedAt: at(12, 12, 40)),
      Visit(id: 'v6', placeCode: 'CHEM', visitedAt: at(14, 15, 0)),
    ];
  }

  /// Records a QR-verified visit. A repeat scan of the same building within
  /// 30 minutes updates the existing visit instead of adding another.
  void recordScan(String placeCode, {String? entranceCode}) {
    final now = DateTime.now();
    final recent = state.where(
      (v) =>
          v.placeCode == placeCode &&
          now.difference(v.visitedAt) < const Duration(minutes: 30),
    );
    final visit = Visit(
      id: recent.isEmpty ? 'v${now.microsecondsSinceEpoch}' : recent.first.id,
      placeCode: placeCode,
      visitedAt: now,
      verified: true,
      entranceCode: entranceCode,
    );
    state = [visit, ...state.where((v) => v.id != visit.id)];
  }

  void remove(String id) => state = state.where((v) => v.id != id).toList();

  void restore(Visit visit) {
    final list = [...state, visit]
      ..sort((a, b) => b.visitedAt.compareTo(a.visitedAt));
    state = list;
  }

  void clear() => state = const [];
}

@immutable
class UserProfile {
  const UserProfile({
    required this.name,
    required this.email,
    this.role,
    this.facultyCode,
    this.majorCode,
    this.studyYear,
  });

  final String name;
  final String email;
  final UserRole? role;
  final String? facultyCode;
  final String? majorCode;
  final int? studyYear;

  String get initials => name
      .split(' ')
      .where((p) => p.isNotEmpty)
      .take(2)
      .map((p) => p[0].toUpperCase())
      .join();

  UserProfile copyWith({
    UserRole? role,
    String? facultyCode,
    String? majorCode,
    bool clearMajor = false,
    int? studyYear,
  }) => UserProfile(
    name: name,
    email: email,
    role: role ?? this.role,
    facultyCode: facultyCode ?? this.facultyCode,
    majorCode: clearMajor ? null : (majorCode ?? this.majorCode),
    studyYear: studyYear ?? this.studyYear,
  );
}

/// The user's profile and onboarding answers. Demo values until Firebase
/// Auth provides the real name and email.
final profileProvider = NotifierProvider<ProfileController, UserProfile>(
  ProfileController.new,
);

class ProfileController extends Notifier<UserProfile> {
  @override
  UserProfile build() => const UserProfile(
    name: 'Alex Smith',
    email: 'alex.smith@university.edu',
    facultyCode: 'ENG',
    majorCode: 'CS',
    studyYear: 3,
  );

  void setRole(UserRole role) => state = state.copyWith(role: role);

  void setFaculty(String code) {
    if (code == state.facultyCode) return;
    state = state.copyWith(facultyCode: code, clearMajor: true);
  }

  void setMajor(String code) => state = state.copyWith(majorCode: code);

  void setStudyYear(int year) => state = state.copyWith(studyYear: year);
}
