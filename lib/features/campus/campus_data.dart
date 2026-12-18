import 'package:flutter/widgets.dart';

import 'campus_models.dart';

/// Demo campus data, matching the places shown in the Figma screens.
/// Replaced by the Firestore `campus_repository` once Firebase is set up.
abstract final class CampusData {
  static const _weekdays = LocalizedText('Sunday – Thursday', 'الأحد – الخميس');
  static const _friday = LocalizedText('Friday', 'الجمعة');
  static const _saturday = LocalizedText('Saturday', 'السبت');
  static const _closed = LocalizedText('Closed', 'مغلق');

  static const places = <Place>[
    Place(
      code: 'LIB',
      name: LocalizedText('Main Library', 'المكتبة الرئيسية'),
      kind: PlaceKind.building,
      category: PlaceCategory.library,
      typeLabel: LocalizedText('Academic Building', 'مبنى أكاديمي'),
      minutes: 3,
      distanceKm: 0.3,
      mapPosition: Offset(0.46, 0.43),
      description: LocalizedText(
        'The university’s central library, with quiet study floors, group rooms, computers and the research archive.',
        'المكتبة المركزية للجامعة، وتضم طوابق للدراسة الهادئة وغرفًا جماعية وأجهزة حاسوب وأرشيف الأبحاث.',
      ),
      entrances: [
        Entrance(
          code: 'LIB-N',
          name: LocalizedText('North Entrance', 'المدخل الشمالي'),
          minutes: 3,
          recommended: true,
        ),
        Entrance(
          code: 'LIB-E',
          name: LocalizedText('East Entrance', 'المدخل الشرقي'),
          minutes: 5,
        ),
        Entrance(
          code: 'LIB-W',
          name: LocalizedText('West Entrance', 'المدخل الغربي'),
          minutes: 7,
        ),
      ],
      floors: [
        Floor(
          name: LocalizedText('Ground Floor', 'الطابق الأرضي'),
          summary: LocalizedText(
            'Reception, Services, Computers',
            'الاستقبال، الخدمات، الحواسيب',
          ),
          placeCodes: ['LIB-COMP'],
        ),
        Floor(
          name: LocalizedText('1st Floor', 'الطابق الأول'),
          summary: LocalizedText(
            'Study Rooms, Group Rooms',
            'غرف الدراسة، الغرف الجماعية',
          ),
        ),
        Floor(
          name: LocalizedText('2nd Floor', 'الطابق الثاني'),
          summary: LocalizedText(
            'Books, Quiet Study',
            'الكتب، الدراسة الهادئة',
          ),
        ),
        Floor(
          name: LocalizedText('3rd Floor', 'الطابق الثالث'),
          summary: LocalizedText('Research, Archives', 'الأبحاث، الأرشيف'),
        ),
      ],
      hours: [
        OpeningHours(
          _weekdays,
          LocalizedText('8:00 AM – 10:00 PM', '٨:٠٠ ص – ١٠:٠٠ م'),
        ),
        OpeningHours(_friday, _closed),
        OpeningHours(
          _saturday,
          LocalizedText('10:00 AM – 6:00 PM', '١٠:٠٠ ص – ٦:٠٠ م'),
        ),
      ],
    ),
    Place(
      code: 'SSV',
      name: LocalizedText('Student Services', 'خدمات الطلاب'),
      kind: PlaceKind.building,
      category: PlaceCategory.service,
      typeLabel: LocalizedText('Services Building', 'مبنى خدمات'),
      minutes: 6,
      distanceKm: 0.5,
      mapPosition: Offset(0.73, 0.37),
      description: LocalizedText(
        'Registration, student cards, financial aid and academic advising in one place.',
        'التسجيل وبطاقات الطلاب والمساعدات المالية والإرشاد الأكاديمي في مكان واحد.',
      ),
      entrances: [
        Entrance(
          code: 'SSV-M',
          name: LocalizedText('Main Entrance', 'المدخل الرئيسي'),
          minutes: 6,
          recommended: true,
        ),
        Entrance(
          code: 'SSV-S',
          name: LocalizedText('South Entrance', 'المدخل الجنوبي'),
          minutes: 8,
        ),
      ],
      floors: [
        Floor(
          name: LocalizedText('Ground Floor', 'الطابق الأرضي'),
          summary: LocalizedText(
            'Registration, Student Cards',
            'التسجيل، بطاقات الطلاب',
          ),
        ),
        Floor(
          name: LocalizedText('1st Floor', 'الطابق الأول'),
          summary: LocalizedText(
            'Financial Aid, Advising',
            'المساعدات المالية، الإرشاد',
          ),
        ),
      ],
      hours: [
        OpeningHours(
          _weekdays,
          LocalizedText('8:00 AM – 3:00 PM', '٨:٠٠ ص – ٣:٠٠ م'),
        ),
        OpeningHours(_friday, _closed),
        OpeningHours(_saturday, _closed),
      ],
    ),
    Place(
      code: 'SCI',
      name: LocalizedText('Science Building', 'مبنى العلوم'),
      kind: PlaceKind.building,
      category: PlaceCategory.academic,
      typeLabel: LocalizedText('Academic Building', 'مبنى أكاديمي'),
      minutes: 7,
      distanceKm: 0.6,
      mapPosition: Offset(0.16, 0.43),
      description: LocalizedText(
        'Lecture halls and teaching labs for the Faculty of Science.',
        'قاعات المحاضرات والمختبرات التعليمية لكلية العلوم.',
      ),
      entrances: [
        Entrance(
          code: 'SCI-N',
          name: LocalizedText('North Entrance', 'المدخل الشمالي'),
          minutes: 7,
          recommended: true,
        ),
        Entrance(
          code: 'SCI-W',
          name: LocalizedText('West Entrance', 'المدخل الغربي'),
          minutes: 9,
        ),
      ],
      floors: [
        Floor(
          name: LocalizedText('Ground Floor', 'الطابق الأرضي'),
          summary: LocalizedText(
            'Lecture Halls A – C',
            'قاعات المحاضرات أ – ج',
          ),
        ),
        Floor(
          name: LocalizedText('1st Floor', 'الطابق الأول'),
          summary: LocalizedText(
            'Physics, Biology Labs',
            'مختبرات الفيزياء والأحياء',
          ),
        ),
        Floor(
          name: LocalizedText('2nd Floor', 'الطابق الثاني'),
          summary: LocalizedText(
            'Chemistry Lab, Offices',
            'مختبر الكيمياء، المكاتب',
          ),
          placeCodes: ['CHEM'],
        ),
      ],
      hours: [
        OpeningHours(
          _weekdays,
          LocalizedText('7:30 AM – 6:00 PM', '٧:٣٠ ص – ٦:٠٠ م'),
        ),
        OpeningHours(_friday, _closed),
        OpeningHours(_saturday, _closed),
      ],
    ),
    Place(
      code: 'CAF',
      name: LocalizedText('Cafeteria', 'الكافتيريا'),
      kind: PlaceKind.building,
      category: PlaceCategory.food,
      typeLabel: LocalizedText('Food & Drinks', 'طعام ومشروبات'),
      minutes: 4,
      distanceKm: 0.35,
      mapPosition: Offset(0.6, 0.62),
      description: LocalizedText(
        'Hot meals, coffee and snacks, with indoor and outdoor seating.',
        'وجبات ساخنة وقهوة ووجبات خفيفة، مع جلسات داخلية وخارجية.',
      ),
      entrances: [
        Entrance(
          code: 'CAF-M',
          name: LocalizedText('Main Entrance', 'المدخل الرئيسي'),
          minutes: 4,
          recommended: true,
        ),
      ],
      floors: [
        Floor(
          name: LocalizedText('Ground Floor', 'الطابق الأرضي'),
          summary: LocalizedText(
            'Food Court, Coffee Bar',
            'ساحة الطعام، ركن القهوة',
          ),
        ),
      ],
      hours: [
        OpeningHours(
          _weekdays,
          LocalizedText('7:00 AM – 8:00 PM', '٧:٠٠ ص – ٨:٠٠ م'),
        ),
        OpeningHours(_friday, _closed),
        OpeningHours(
          _saturday,
          LocalizedText('9:00 AM – 4:00 PM', '٩:٠٠ ص – ٤:٠٠ م'),
        ),
      ],
    ),
    Place(
      code: 'ENG',
      name: LocalizedText('Engineering Building', 'مبنى الهندسة'),
      kind: PlaceKind.building,
      category: PlaceCategory.academic,
      typeLabel: LocalizedText('Academic Building', 'مبنى أكاديمي'),
      minutes: 9,
      distanceKm: 0.8,
      mapPosition: Offset(0.3, 0.2),
      description: LocalizedText(
        'Classrooms, design studios and computer labs for the Faculty of Engineering.',
        'قاعات دراسية واستوديوهات تصميم ومختبرات حاسوب لكلية الهندسة.',
      ),
      entrances: [
        Entrance(
          code: 'ENG-E',
          name: LocalizedText('East Entrance', 'المدخل الشرقي'),
          minutes: 9,
          recommended: true,
        ),
        Entrance(
          code: 'ENG-S',
          name: LocalizedText('South Entrance', 'المدخل الجنوبي'),
          minutes: 10,
        ),
      ],
      floors: [
        Floor(
          name: LocalizedText('Ground Floor', 'الطابق الأرضي'),
          summary: LocalizedText(
            'Classrooms, Workshops',
            'القاعات الدراسية، الورش',
          ),
        ),
        Floor(
          name: LocalizedText('1st Floor', 'الطابق الأول'),
          summary: LocalizedText(
            'Computer Lab, Studios',
            'مختبر الحاسوب، الاستوديوهات',
          ),
          placeCodes: ['CSLAB'],
        ),
      ],
      hours: [
        OpeningHours(
          _weekdays,
          LocalizedText('7:30 AM – 9:00 PM', '٧:٣٠ ص – ٩:٠٠ م'),
        ),
        OpeningHours(_friday, _closed),
        OpeningHours(_saturday, _closed),
      ],
    ),
    Place(
      code: 'CHEM',
      name: LocalizedText('Chemistry Lab', 'مختبر الكيمياء'),
      kind: PlaceKind.room,
      category: PlaceCategory.lab,
      typeLabel: LocalizedText('Lab', 'مختبر'),
      minutes: 7,
      distanceKm: 0.6,
      mapPosition: Offset(0.16, 0.43),
      buildingCode: 'SCI',
      floor: LocalizedText('2nd Floor', 'الطابق الثاني'),
      description: LocalizedText(
        'Teaching lab for general and organic chemistry. Lab coats required.',
        'مختبر تعليمي للكيمياء العامة والعضوية. ارتداء معطف المختبر إلزامي.',
      ),
    ),
    Place(
      code: 'CSLAB',
      name: LocalizedText('Computer Lab', 'مختبر الحاسوب'),
      kind: PlaceKind.room,
      category: PlaceCategory.lab,
      typeLabel: LocalizedText('Lab', 'مختبر'),
      minutes: 9,
      distanceKm: 0.8,
      mapPosition: Offset(0.3, 0.2),
      buildingCode: 'ENG',
      floor: LocalizedText('1st Floor', 'الطابق الأول'),
      description: LocalizedText(
        '60 workstations with engineering software. Open to all students.',
        '٦٠ جهازًا مزودًا ببرامج هندسية، ومتاح لجميع الطلاب.',
      ),
    ),
    Place(
      code: 'LIB-COMP',
      name: LocalizedText('Library Computers', 'حواسيب المكتبة'),
      kind: PlaceKind.room,
      category: PlaceCategory.service,
      typeLabel: LocalizedText('Study Space', 'مساحة دراسية'),
      minutes: 3,
      distanceKm: 0.3,
      mapPosition: Offset(0.46, 0.43),
      buildingCode: 'LIB',
      floor: LocalizedText('Ground Floor', 'الطابق الأرضي'),
      description: LocalizedText(
        'Public computers and printers next to the library reception.',
        'حواسيب وطابعات عامة بجوار استقبال المكتبة.',
      ),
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
