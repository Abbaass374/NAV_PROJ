import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// The MedWay text styles ("MedWay / …" in Figma).
///
/// English uses Inter; Arabic uses Noto Sans Arabic with the "Arabic …"
/// styles from the kit, so every screen picks the right one through
/// `AppTypography.of(context)` without checking the locale itself.
@immutable
class AppTypography extends ThemeExtension<AppTypography> {
  const AppTypography({
    required this.display,
    required this.title,
    required this.heading,
    required this.section,
    required this.body,
    required this.label,
    required this.small,
    required this.caption,
    required this.micro,
    required this.button,
  });

  /// Widget tests turn this off: google_fonts would try to download fonts.
  static bool useGoogleFonts = true;

  /// Display: Inter Bold 42 / 49.
  final TextStyle display;

  /// Title: Inter Bold 29 / 35 (Arabic Title: Bold 25 / 39).
  final TextStyle title;

  /// Heading: Inter Bold 23 / 29.
  final TextStyle heading;

  /// Section: Inter Semi Bold 15 / 20.
  final TextStyle section;

  /// Body: Inter Regular 15 / 22.
  final TextStyle body;

  /// Label: Inter Semi Bold 14 / 19 (Arabic Label: SemiBold 14 / 24).
  final TextStyle label;

  /// Small: Inter Regular 13 / 18 (Arabic Body: Regular 13 / 22).
  final TextStyle small;

  /// Caption: Inter Regular 11 / 15 (Arabic Caption: Regular 11 / 19).
  final TextStyle caption;

  /// Micro: Inter Semi Bold 10 / 13 — chips and tab labels.
  final TextStyle micro;

  /// Button: Inter Semi Bold 15 / 20.
  final TextStyle button;

  static AppTypography of(BuildContext context) =>
      Theme.of(context).extension<AppTypography>()!;

  factory AppTypography.forLanguage(String languageCode) =>
      languageCode == 'ar' ? _arabicSet() : _englishSet();

  static AppTypography _englishSet() => AppTypography(
    display: inter(42, FontWeight.w700, 49),
    title: inter(29, FontWeight.w700, 35),
    heading: inter(23, FontWeight.w700, 29),
    section: inter(15, FontWeight.w600, 20),
    body: inter(15, FontWeight.w400, 22),
    label: inter(14, FontWeight.w600, 19),
    small: inter(13, FontWeight.w400, 18),
    caption: inter(11, FontWeight.w400, 15),
    micro: inter(10, FontWeight.w600, 13),
    button: inter(15, FontWeight.w600, 20),
  );

  static AppTypography _arabicSet() => AppTypography(
    display: arabic(36, FontWeight.w700, 50),
    title: arabic(25, FontWeight.w700, 39),
    heading: arabic(21, FontWeight.w700, 32),
    section: arabic(14, FontWeight.w600, 24),
    body: arabic(14, FontWeight.w400, 24),
    label: arabic(14, FontWeight.w600, 24),
    small: arabic(13, FontWeight.w400, 22),
    caption: arabic(11, FontWeight.w400, 19),
    micro: arabic(11, FontWeight.w400, 19),
    button: arabic(14, FontWeight.w600, 24),
  );

  /// An Inter style. Arabic characters inside it fall back to Noto Sans
  /// Arabic, e.g. when someone types Arabic into the English search field.
  static TextStyle inter(double size, FontWeight weight, double lineHeight) {
    final base = TextStyle(
      fontSize: size,
      fontWeight: weight,
      height: lineHeight / size,
      letterSpacing: 0,
      color: AppColors.ink,
    );
    if (!useGoogleFonts) return base.copyWith(fontFamily: 'Inter');
    final fallback = GoogleFonts.notoSansArabic(fontWeight: weight).fontFamily;
    return GoogleFonts.inter(
      textStyle: base,
    ).copyWith(fontFamilyFallback: [?fallback]);
  }

  /// A Noto Sans Arabic style, also used for Arabic names shown on English
  /// screens (the bilingual search results and place headers).
  static TextStyle arabic(double size, FontWeight weight, double lineHeight) {
    final base = TextStyle(
      fontSize: size,
      fontWeight: weight,
      height: lineHeight / size,
      letterSpacing: 0,
      color: AppColors.ink,
    );
    if (!useGoogleFonts) return base.copyWith(fontFamily: 'Noto Sans Arabic');
    return GoogleFonts.notoSansArabic(textStyle: base);
  }

  @override
  AppTypography copyWith() => this;

  @override
  AppTypography lerp(ThemeExtension<AppTypography>? other, double t) =>
      other is AppTypography && t >= 0.5 ? other : this;
}
