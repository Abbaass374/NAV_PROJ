import 'package:flutter/widgets.dart';

/// Text stored in both app languages, as in Firestore (`name: {en, ar}`).
@immutable
class LocalizedText {
  const LocalizedText(this.en, this.ar);

  final String en;
  final String ar;

  String resolve(String languageCode) => languageCode == 'ar' ? ar : en;

  String of(BuildContext context) =>
      resolve(Localizations.localeOf(context).languageCode);
}

enum PlaceKind { building, room }

enum PlaceCategory {
  academic(LocalizedText('Academic Building', 'مبنى أكاديمي')),
  lab(LocalizedText('Lab', 'مختبر')),
  service(LocalizedText('Building', 'مبنى')),
  food(LocalizedText('Cafeteria', 'كافتيريا')),
  library(LocalizedText('Library', 'مكتبة'));

  const PlaceCategory(this.label);

  /// Short label used in search results ("Library · 3 min").
  final LocalizedText label;
}

@immutable
class Entrance {
  const Entrance({
    required this.code,
    required this.name,
    required this.minutes,
    this.recommended = false,
  });

  final String code;
  final LocalizedText name;
  final int minutes;
  final bool recommended;
}

@immutable
class Floor {
  const Floor({
    required this.name,
    required this.summary,
    this.placeCodes = const [],
  });

  final LocalizedText name;

  /// "Reception, Services, Computers".
  final LocalizedText summary;

  /// Rooms on this floor that have their own place screen.
  final List<String> placeCodes;
}

@immutable
class OpeningHours {
  const OpeningHours(this.days, this.hours);

  final LocalizedText days;
  final LocalizedText hours;
}

@immutable
class Place {
  const Place({
    required this.code,
    required this.name,
    required this.kind,
    required this.category,
    required this.typeLabel,
    required this.minutes,
    required this.distanceKm,
    required this.lat,
    required this.lng,
    required this.mapPosition,
    required this.description,
    this.buildingCode,
    this.floor,
    this.entrances = const [],
    this.floors = const [],
    this.hours = const [],
  });

  final String code;
  final LocalizedText name;
  final PlaceKind kind;
  final PlaceCategory category;

  /// Longer label for the details header ("Academic Building · 3 min").
  final LocalizedText typeLabel;

  /// Walking time from the user's current position (demo value).
  final int minutes;
  final double distanceKm;

  /// Real position (WGS84), as dropped on Google Maps.
  final double lat;
  final double lng;

  /// Position on the campus artwork, as fractions of its width and height.
  /// Used by the drawn map until the Google Map replaces it.
  final Offset mapPosition;

  final LocalizedText description;

  /// For rooms: the building they are in, and which floor.
  final String? buildingCode;
  final LocalizedText? floor;

  /// For buildings only.
  final List<Entrance> entrances;
  final List<Floor> floors;
  final List<OpeningHours> hours;

  bool get isBuilding => kind == PlaceKind.building;
}

@immutable
class Visit {
  const Visit({
    required this.id,
    required this.placeCode,
    required this.visitedAt,
    this.verified = false,
    this.entranceCode,
  });

  final String id;
  final String placeCode;
  final DateTime visitedAt;

  /// True when the visit was recorded by scanning the entrance QR code.
  final bool verified;
  final String? entranceCode;
}

enum UserRole { student, staff, visitor }

@immutable
class Faculty {
  const Faculty(this.code, this.name, this.majors);

  final String code;
  final LocalizedText name;
  final List<Major> majors;
}

@immutable
class Major {
  const Major(this.code, this.name);

  final String code;
  final LocalizedText name;
}
