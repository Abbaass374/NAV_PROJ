import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../core/theme/app_colors.dart';
import '../l10n/gen/app_localizations.dart';

/// Shown while the app checks whether someone is signed in. Matches the
/// native launch screen (flutter_native_splash), so the hand-over is
/// invisible: the logo, centred, on the app background.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  /// Logo size on the native splash (Android 12 icon area is 192 dp; the
  /// logo sits inside it).
  static const logoSize = 128.0;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: SvgPicture.asset(
            'assets/art/logo.svg',
            width: logoSize,
            height: logoSize,
            semanticsLabel: AppLocalizations.of(context).appTitle,
          ),
        ),
      ),
    );
  }
}
