import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';
import 'app_typography.dart';

abstract final class AppTheme {
  static final _cache = <String, ThemeData>{};

  static ThemeData light(String languageCode) =>
      _cache.putIfAbsent(languageCode, () => _build(languageCode));

  static ThemeData _build(String languageCode) {
    final type = AppTypography.forLanguage(languageCode);
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.orange,
      primary: AppColors.orange,
      onPrimary: Colors.white,
      surface: AppColors.background,
      onSurface: AppColors.ink,
      error: AppColors.danger,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
      fontFamily: type.body.fontFamily,
      textTheme: TextTheme(
        displayLarge: type.display,
        headlineLarge: type.title,
        headlineMedium: type.heading,
        titleMedium: type.section,
        bodyLarge: type.body,
        bodyMedium: type.small,
        bodySmall: type.caption,
        labelLarge: type.button,
        labelMedium: type.label,
        labelSmall: type.micro,
      ),
      extensions: [type],
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: const AppBarTheme(
        systemOverlayStyle: SystemUiOverlayStyle.dark,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.navy,
        contentTextStyle: type.small.copyWith(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.background,
        showDragHandle: true,
        dragHandleColor: AppColors.border,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
        ),
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.orange,
        selectionHandleColor: AppColors.orange,
      ),
    );
  }
}
