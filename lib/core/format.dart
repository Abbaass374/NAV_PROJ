import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../l10n/gen/app_localizations.dart';

/// Number and date formatting that matches the design: Arabic screens use
/// Arabic-Indic digits ("٣ دقائق"), English screens use Latin digits.
extension AppFormat on BuildContext {
  String get languageCode => Localizations.localeOf(this).languageCode;

  bool get isArabic => languageCode == 'ar';

  /// Joins parts of a subtitle ("Library · 3 min"). Arabic uses the Arabic
  /// comma: in Noto Sans Arabic a middle dot looks like the digit zero (٠),
  /// so "مكتبة · ٣" would read as "٣٠".
  String joinParts(List<String> parts) => parts.join(isArabic ? '، ' : ' · ');

  /// Rewrites 0–9 as ٠–٩ when the app is in Arabic.
  String digits(Object value) {
    final text = value.toString();
    if (!isArabic) return text;
    const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return text.replaceAllMapped(
      RegExp(r'[0-9]'),
      (m) => arabic[int.parse(m[0]!)],
    );
  }

  /// "3 min" / "٣ دقائق".
  String minutesText(int minutes) =>
      AppLocalizations.of(this).minutes(minutes, digits(minutes));

  /// "1.2 km" / "١٫٢ كم".
  String kilometresText(double km) {
    final value = km.toStringAsFixed(1);
    return AppLocalizations.of(
      this,
    ).kilometres(isArabic ? digits(value).replaceAll('.', '٫') : value);
  }

  /// "9:41 AM" / "٩:٤١ ص".
  String timeText(DateTime time) =>
      digits(DateFormat.jm(languageCode).format(time));

  /// "Today", "Yesterday", "Dec 10" — used in the visit history.
  String dayText(DateTime time, {DateTime? now}) {
    final l10n = AppLocalizations.of(this);
    final days = _daysBetween(time, now ?? DateTime.now());
    if (days <= 0) return l10n.today;
    if (days == 1) return l10n.yesterday;
    return digits(DateFormat.MMMd(languageCode).format(time));
  }

  /// "2 days ago", "1 week ago" — used in the recent visits list.
  String relativeDayText(DateTime time, {DateTime? now}) {
    final l10n = AppLocalizations.of(this);
    final days = _daysBetween(time, now ?? DateTime.now());
    if (days <= 0) return l10n.today;
    if (days < 7) return l10n.daysAgo(days, digits(days));
    final weeks = days ~/ 7;
    return l10n.weeksAgo(weeks, digits(weeks));
  }
}

int _daysBetween(DateTime from, DateTime to) {
  final a = DateTime(from.year, from.month, from.day);
  final b = DateTime(to.year, to.month, to.day);
  return b.difference(a).inDays;
}
