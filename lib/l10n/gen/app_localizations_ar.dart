// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'دليل الحرم';

  @override
  String get welcomeTagline => 'اعثر على طريقك داخل الحرم الجامعي';

  @override
  String get continueWithGoogle => 'المتابعة باستخدام Google';

  @override
  String get continueWithApple => 'المتابعة باستخدام Apple';

  @override
  String get roleQuestion => 'ما الذي يصفك بشكل أفضل؟';

  @override
  String get roleInstructions => 'اختر دورك للبدء بتجربة مخصصة لك.';

  @override
  String get roleStudent => 'طالب';

  @override
  String get roleStudentDescription =>
      'الوصول إلى المقررات والمباني وخدمات الحرم.';

  @override
  String get roleStaff => 'موظف';

  @override
  String get roleStaffDescription => 'اعثر على المكاتب والاجتماعات والموارد.';

  @override
  String get roleVisitor => 'زائر';

  @override
  String get roleVisitorDescription => 'استكشف الحرم الجامعي وأهم المواقع.';

  @override
  String get academicTitle => 'أخبرنا عن دراستك';

  @override
  String get faculty => 'الكلية';

  @override
  String get major => 'التخصص';

  @override
  String get studyYear => 'السنة الدراسية';

  @override
  String get selectPlaceholder => 'اختر';

  @override
  String studyYearValue(String year) {
    String _temp0 = intl.Intl.selectLogic(year, {
      '1': 'السنة الأولى',
      '2': 'السنة الثانية',
      '3': 'السنة الثالثة',
      '4': 'السنة الرابعة',
      '5': 'السنة الخامسة',
      'other': 'السنة $year',
    });
    return '$_temp0';
  }

  @override
  String get continueButton => 'متابعة';

  @override
  String get verifyEmailTitle => 'تحقق من بريدك الجامعي';

  @override
  String get verifyEmailInstructions =>
      'يساعدنا ذلك على تأكيد هويتك ومنحك ميزات إضافية.';

  @override
  String get verified => 'موثّق';

  @override
  String get useAnotherEmail => 'استخدام بريد آخر';

  @override
  String get comingSoon => 'ستتوفر في إصدار لاحق';

  @override
  String get tabHome => 'الرئيسية';

  @override
  String get tabSearch => 'بحث';

  @override
  String get tabHistory => 'السجل';

  @override
  String get tabProfile => 'حسابي';

  @override
  String get searchHint => 'إلى أين تريد الذهاب؟';

  @override
  String get scanQr => 'مسح رمز QR';

  @override
  String get categoryAcademic => 'المباني الأكاديمية';

  @override
  String get categoryLabs => 'المختبرات';

  @override
  String get categoryServices => 'الخدمات';

  @override
  String get categoryFood => 'الطعام';

  @override
  String get categoryLibrary => 'المكتبة';

  @override
  String get recentVisits => 'الزيارات الأخيرة';

  @override
  String get noRecentVisits => 'ستظهر هنا الأماكن التي تزورها.';

  @override
  String get filterAll => 'الكل';

  @override
  String get filterBuildings => 'المباني';

  @override
  String get filterRooms => 'الغرف';

  @override
  String get filterServices => 'الخدمات';

  @override
  String get filterLabs => 'المختبرات';

  @override
  String noResults(String query) {
    return 'لا توجد أماكن تطابق “$query”';
  }

  @override
  String get overview => 'نظرة عامة';

  @override
  String get entrances => 'المداخل';

  @override
  String get hours => 'الساعات';

  @override
  String get chooseEntrance => 'اختر المدخل';

  @override
  String get recommended => 'موصى به';

  @override
  String get navigate => 'التنقل';

  @override
  String get about => 'عن المكان';

  @override
  String get location => 'الموقع';

  @override
  String inBuilding(String floor, String building) {
    return '$floor، $building';
  }

  @override
  String get openBuilding => 'فتح المبنى';

  @override
  String routeEta(String duration, String time) {
    return '$duration، الوصول $time';
  }

  @override
  String get arrivedTitle => 'لقد وصلت!';

  @override
  String get recenter => 'توسيط الخريطة';

  @override
  String get endRoute => 'إنهاء المسار';

  @override
  String get scanTitle => 'امسح رمز QR\nعند المدخل';

  @override
  String get scanDemoHint => 'تجريبي: اضغط على الإطار لمحاكاة المسح';

  @override
  String get flash => 'الفلاش';

  @override
  String get qrEntryTitle => 'جارٍ فتح المبنى…';

  @override
  String get directory => 'الدليل';

  @override
  String get details => 'التفاصيل';

  @override
  String get indoorMapSoon => 'الخريطة الداخلية قريبًا';

  @override
  String get placesOnFloor => 'الأماكن في هذا الطابق';

  @override
  String get visitHistory => 'سجل الزيارات';

  @override
  String get clearAll => 'مسح الكل';

  @override
  String get clearAllTitle => 'مسح كل الزيارات؟';

  @override
  String get clearAllBody => 'سيؤدي هذا إلى حذف سجل زياراتك بالكامل.';

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'حذف';

  @override
  String get visitDeleted => 'تم حذف الزيارة';

  @override
  String get undo => 'تراجع';

  @override
  String get noVisits => 'لا توجد زيارات بعد';

  @override
  String get noVisitsBody => 'امسح رمز QR عند مدخل أي مبنى لتسجيل زيارة.';

  @override
  String get verifiedVisit => 'زيارة موثّقة';

  @override
  String get today => 'اليوم';

  @override
  String get yesterday => 'أمس';

  @override
  String daysAgo(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قبل $countText يومًا',
      few: 'قبل $countText أيام',
      two: 'قبل يومين',
      one: 'أمس',
    );
    return '$_temp0';
  }

  @override
  String weeksAgo(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قبل $countText أسبوعًا',
      few: 'قبل $countText أسابيع',
      two: 'قبل أسبوعين',
      one: 'قبل أسبوع',
    );
    return '$_temp0';
  }

  @override
  String minutes(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText دقيقة',
      few: '$countText دقائق',
      two: 'دقيقتان',
      one: 'دقيقة واحدة',
    );
    return '$_temp0';
  }

  @override
  String kilometres(String value) {
    return '$value كم';
  }

  @override
  String get language => 'اللغة';

  @override
  String get english => 'English';

  @override
  String get arabic => 'العربية';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get accountSecurity => 'الحساب والأمان';

  @override
  String get helpSupport => 'المساعدة والدعم';

  @override
  String get aboutApp => 'عن دليل الحرم';

  @override
  String get logOut => 'تسجيل الخروج';

  @override
  String get back => 'رجوع';
}
