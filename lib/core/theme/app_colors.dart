import 'package:flutter/widgets.dart';

/// Colours from the MedWay Figma file (UI Kit + screens 01–15).
abstract final class AppColors {
  // Brand
  static const orange = Color(0xFFFF7800);
  static const orangeTint = Color(0xFFFFF0DE); // student icon tile
  static const selectedSurface = Color(0xFFFFFAF3); // selected card / row
  static const navy = Color(0xFF102B42); // headings on kit, chip text, icons
  static const buttonDark = Color(0xFF14162A);

  // Text
  static const ink = Color(0xFF142633);
  static const muted = Color(0xFF677788);

  // Surfaces
  static const background = Color(0xFFF7F8FA);
  static const surface = Color(0xFFFFFFFF);
  static const subtle = Color(0xFFEDF1F5); // chips, icon tiles
  static const border = Color(0xFFE1E6EC);
  static const blueTint = Color(0xFFE8F2FF); // staff icon tile

  // Status
  static const success = Color(0xFF08A550);
  static const successTint = Color(0xFFDDF6E6);
  static const danger = Color(0xFFD84B4B);

  // Map & navigation
  static const mapGround = Color(0xFFEAF0E8);
  static const routeBlue = Color(0xFF347AF2);
  static const routeSubtitle = Color(0xFFDAE5EE);

  // QR scanner
  static const scannerBackground = Color(0xFF172127);
  static const scannerIcon = Color(0xFFDCE3E9);
}
