import 'package:flutter/widgets.dart';

import 'campus_models.dart';

/// Campus data for the demo: the real E-JUST main-campus buildings with
/// their coordinates (collected by the team, 2026-12-18).
///
/// - What's inside each building (floors, opening hours, descriptions) is
///   sample content until indoor data is collected.
/// - `minutes` and `distanceKm` are straight-line distances from the drawn
///   map's "you are here" dot ([currentPosition] ≈ 30.858565, 29.564090)
///   at 80 m a minute.
/// - `mapPosition` places each pin on the drawn map from its coordinates
///   (campus box 30.8578–30.8612 N, 29.5620–29.5664 E, scaled into
///   0.1–0.9), so pins keep their real layout until Google Maps replaces it.
abstract final class CampusData {
  static const _weekdays = LocalizedText('Sunday – Thursday', 'الأحد – الخميس');
  static const _friday = LocalizedText('Friday', 'الجمعة');
  static const _saturday = LocalizedText('Saturday', 'السبت');
  static const _closed = LocalizedText('Closed', 'مغلق');
  static const _mainEntrance = LocalizedText('Main Entrance', 'المدخل الرئيسي');

  // Sample opening hours.
  static const _officeHours = [
    OpeningHours(
      _weekdays,
      LocalizedText('8:00 AM – 4:00 PM', '٨:٠٠ ص – ٤:٠٠ م'),
    ),
    OpeningHours(_friday, _closed),
    OpeningHours(_saturday, _closed),
  ];
  static const _libraryHours = [
    OpeningHours(
      _weekdays,
      LocalizedText('8:00 AM – 8:00 PM', '٨:٠٠ ص – ٨:٠٠ م'),
    ),
    OpeningHours(_friday, _closed),
    OpeningHours(
      _saturday,
      LocalizedText('10:00 AM – 4:00 PM', '١٠:٠٠ ص – ٤:٠٠ م'),
    ),
  ];

  /// Midpoint of the seven buildings; where the map opens.
  static const campusCenterLat = 30.8595;
  static const campusCenterLng = 29.5642;

  static const places = <Place>[
    Place(
      code: 'ADMIN',
      name: LocalizedText('Administrative Building', 'المبنى الإداري'),
      kind: PlaceKind.building,
      category: PlaceCategory.service,
      typeLabel: LocalizedText('Administrative Building', 'مبنى إداري'),
      minutes: 4,
      distanceKm: 0.25,
      lat: 30.860364,
      lng: 29.562577,
      mapPosition: Offset(0.205, 0.297),
      description: LocalizedText(
        'University administration and student services offices.',
        'مكاتب إدارة الجامعة وخدمات الطلاب.',
      ),
      entrances: [
        Entrance(
          code: 'ADMIN-M',
          name: _mainEntrance,
          minutes: 4,
          recommended: true,
        ),
      ],
      // Sample content until indoor data is collected.
      floors: [
        Floor(
          name: LocalizedText('Ground Floor', 'الطابق الأرضي'),
          summary: LocalizedText(
            'Reception, Student Affairs',
            'الاستقبال، شؤون الطلاب',
          ),
        ),
        Floor(
          name: LocalizedText('1st Floor', 'الطابق الأول'),
          summary: LocalizedText('Administration Offices', 'المكاتب الإدارية'),
        ),
      ],
      hours: _officeHours,
    ),
    Place(
      code: 'LIB',
      name: LocalizedText('Library', 'المكتبة'),
      kind: PlaceKind.building,
      category: PlaceCategory.library,
      typeLabel: LocalizedText('Library', 'مكتبة'),
      minutes: 3,
      distanceKm: 0.19,
      lat: 30.860241,
      lng: 29.563654,
      mapPosition: Offset(0.401, 0.326),
      description: LocalizedText(
        'The university library: books, study spaces and computers.',
        'مكتبة الجامعة: الكتب وأماكن الدراسة والحواسيب.',
      ),
      entrances: [
        Entrance(
          code: 'LIB-M',
          name: _mainEntrance,
          minutes: 3,
          recommended: true,
        ),
      ],
      // Sample content until indoor data is collected.
      floors: [
        Floor(
          name: LocalizedText('Ground Floor', 'الطابق الأرضي'),
          summary: LocalizedText('Reception, Computers', 'الاستقبال، الحواسيب'),
        ),
        Floor(
          name: LocalizedText('1st Floor', 'الطابق الأول'),
          summary: LocalizedText(
            'Reading Halls, Study Rooms',
            'قاعات القراءة، غرف الدراسة',
          ),
        ),
      ],
      hours: _libraryHours,
    ),
    Place(
      code: 'RED',
      name: LocalizedText('Red Hall', 'القاعة الحمراء'),
      kind: PlaceKind.building,
      category: PlaceCategory.academic,
      typeLabel: LocalizedText('Academic Building', 'مبنى أكاديمي'),
      minutes: 4,
      distanceKm: 0.24,
      lat: 30.860717,
      lng: 29.564427,
      mapPosition: Offset(0.541, 0.214),
      description: LocalizedText(
        'Lecture halls and classrooms.',
        'قاعات محاضرات وفصول دراسية.',
      ),
      entrances: [
        Entrance(
          code: 'RED-M',
          name: _mainEntrance,
          minutes: 4,
          recommended: true,
        ),
      ],
      // Sample content until indoor data is collected.
      floors: [
        Floor(
          name: LocalizedText('Ground Floor', 'الطابق الأرضي'),
          summary: LocalizedText(
            'Lecture Halls, Classrooms',
            'قاعات المحاضرات، الفصول',
          ),
        ),
        Floor(
          name: LocalizedText('1st Floor', 'الطابق الأول'),
          summary: LocalizedText('Classrooms, Offices', 'الفصول، المكاتب'),
        ),
      ],
      hours: _officeHours,
    ),
    Place(
      code: 'GREEN',
      name: LocalizedText('Green Hall', 'القاعة الخضراء'),
      kind: PlaceKind.building,
      category: PlaceCategory.academic,
      typeLabel: LocalizedText('Academic Building', 'مبنى أكاديمي'),
      minutes: 3,
      distanceKm: 0.21,
      lat: 30.859675,
      lng: 29.565821,
      mapPosition: Offset(0.795, 0.459),
      description: LocalizedText(
        'Lecture halls and classrooms.',
        'قاعات محاضرات وفصول دراسية.',
      ),
      entrances: [
        Entrance(
          code: 'GREEN-M',
          name: _mainEntrance,
          minutes: 3,
          recommended: true,
        ),
      ],
      // Sample content until indoor data is collected.
      floors: [
        Floor(
          name: LocalizedText('Ground Floor', 'الطابق الأرضي'),
          summary: LocalizedText(
            'Lecture Halls, Classrooms',
            'قاعات المحاضرات، الفصول',
          ),
        ),
        Floor(
          name: LocalizedText('1st Floor', 'الطابق الأول'),
          summary: LocalizedText('Classrooms, Offices', 'الفصول، المكاتب'),
        ),
      ],
      hours: _officeHours,
    ),
    Place(
      code: 'YELLOW',
      name: LocalizedText('Yellow Hall', 'القاعة الصفراء'),
      kind: PlaceKind.building,
      category: PlaceCategory.academic,
      typeLabel: LocalizedText('Academic Building', 'مبنى أكاديمي'),
      minutes: 1,
      distanceKm: 0.03,
      lat: 30.85826,
      lng: 29.564007,
      mapPosition: Offset(0.465, 0.792),
      description: LocalizedText(
        'Lecture halls and classrooms.',
        'قاعات محاضرات وفصول دراسية.',
      ),
      entrances: [
        Entrance(
          code: 'YELLOW-M',
          name: _mainEntrance,
          minutes: 1,
          recommended: true,
        ),
      ],
      // Sample content until indoor data is collected.
      floors: [
        Floor(
          name: LocalizedText('Ground Floor', 'الطابق الأرضي'),
          summary: LocalizedText(
            'Lecture Halls, Classrooms',
            'قاعات المحاضرات، الفصول',
          ),
        ),
        Floor(
          name: LocalizedText('1st Floor', 'الطابق الأول'),
          summary: LocalizedText('Classrooms, Offices', 'الفصول، المكاتب'),
        ),
      ],
      hours: _officeHours,
    ),
    Place(
      code: 'B7',
      name: LocalizedText('B7', 'مبنى B7'),
      kind: PlaceKind.building,
      category: PlaceCategory.academic,
      typeLabel: LocalizedText('Academic Building', 'مبنى أكاديمي'),
      minutes: 2,
      distanceKm: 0.15,
      lat: 30.859593,
      lng: 29.563127,
      mapPosition: Offset(0.305, 0.478),
      description: LocalizedText(
        'Classrooms, labs and offices.',
        'فصول دراسية ومختبرات ومكاتب.',
      ),
      entrances: [
        Entrance(
          code: 'B7-M',
          name: _mainEntrance,
          minutes: 2,
          recommended: true,
        ),
      ],
      // Sample content until indoor data is collected.
      floors: [
        Floor(
          name: LocalizedText('Ground Floor', 'الطابق الأرضي'),
          summary: LocalizedText(
            'Lecture Halls, Classrooms',
            'قاعات المحاضرات، الفصول',
          ),
        ),
        Floor(
          name: LocalizedText('1st Floor', 'الطابق الأول'),
          summary: LocalizedText('Classrooms, Offices', 'الفصول، المكاتب'),
        ),
      ],
      hours: _officeHours,
    ),
    Place(
      code: 'B10',
      name: LocalizedText('B10', 'مبنى B10'),
      kind: PlaceKind.building,
      category: PlaceCategory.academic,
      typeLabel: LocalizedText('Academic Building', 'مبنى أكاديمي'),
      minutes: 1,
      distanceKm: 0.05,
      lat: 30.858922,
      lng: 29.56374,
      mapPosition: Offset(0.416, 0.636),
      description: LocalizedText(
        'Classrooms, labs and offices.',
        'فصول دراسية ومختبرات ومكاتب.',
      ),
      entrances: [
        Entrance(
          code: 'B10-M',
          name: _mainEntrance,
          minutes: 1,
          recommended: true,
        ),
      ],
      // Sample content until indoor data is collected.
      floors: [
        Floor(
          name: LocalizedText('Ground Floor', 'الطابق الأرضي'),
          summary: LocalizedText(
            'Lecture Halls, Classrooms',
            'قاعات المحاضرات، الفصول',
          ),
        ),
        Floor(
          name: LocalizedText('1st Floor', 'الطابق الأول'),
          summary: LocalizedText('Classrooms, Offices', 'الفصول، المكاتب'),
        ),
      ],
      hours: _officeHours,
    ),
  ];

  /// Where the user is standing on the campus artwork (demo value).
  static const currentPosition = Offset(0.48, 0.72);

  static const faculties = <Faculty>[
    Faculty('ENG', LocalizedText('Engineering', 'الهندسة'), [
      Major('CS', LocalizedText('Computer Science', 'علوم الحاسوب')),
      Major(
        'EE',
        LocalizedText('Electrical Engineering', 'الهندسة الكهربائية'),
      ),
      Major(
        'ME',
        LocalizedText('Mechanical Engineering', 'الهندسة الميكانيكية'),
      ),
      Major('CE', LocalizedText('Civil Engineering', 'الهندسة المدنية')),
    ]),
    Faculty('SCI', LocalizedText('Science', 'العلوم'), [
      Major('CHEM', LocalizedText('Chemistry', 'الكيمياء')),
      Major('PHYS', LocalizedText('Physics', 'الفيزياء')),
      Major('BIO', LocalizedText('Biology', 'الأحياء')),
    ]),
    Faculty('MED', LocalizedText('Medicine', 'الطب'), [
      Major('MD', LocalizedText('Medicine', 'الطب البشري')),
      Major('PHARM', LocalizedText('Pharmacy', 'الصيدلة')),
      Major('NURS', LocalizedText('Nursing', 'التمريض')),
    ]),
    Faculty('BUS', LocalizedText('Business', 'إدارة الأعمال'), [
      Major('ACC', LocalizedText('Accounting', 'المحاسبة')),
      Major('MKT', LocalizedText('Marketing', 'التسويق')),
      Major('FIN', LocalizedText('Finance', 'التمويل')),
    ]),
  ];

  static const studyYears = [1, 2, 3, 4, 5];
}
