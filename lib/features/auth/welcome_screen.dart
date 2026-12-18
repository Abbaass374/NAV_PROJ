import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_button.dart';
import '../../l10n/gen/app_localizations.dart';

/// 01 · Welcome & Sign In
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = AppTypography.of(context);
    final size = MediaQuery.sizeOf(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: Stack(
          children: [
            // Faded campus map filling the lower half.
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: size.height * 0.52,
              child: SvgPicture.asset(
                'assets/art/welcome_map.svg',
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                excludeFromSemantics: true,
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(height: (size.height * 0.105).clamp(24, 88)),
                    Center(
                      child: SvgPicture.asset(
                        'assets/art/logo.svg',
                        width: 116,
                        height: 116,
                        semanticsLabel: l10n.appTitle,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      l10n.appTitle,
                      textAlign: TextAlign.center,
                      style: type.display.copyWith(color: AppColors.navy),
                    ),
                    const SizedBox(height: 11),
                    Text(
                      l10n.welcomeTagline,
                      textAlign: TextAlign.center,
                      style: type.body.copyWith(color: AppColors.muted),
                    ),
                    const Spacer(),
                    // Firebase Google sign-in is wired in here once set up.
                    AppButton(
                      label: l10n.continueWithGoogle,
                      variant: AppButtonVariant.white,
                      leading: SvgPicture.asset(
                        'assets/art/google.svg',
                        width: 22,
                        height: 22,
                      ),
                      onPressed: () => context.go('/onboarding/role'),
                    ),
                    const SizedBox(height: 17),
                    AppButton(
                      label: l10n.continueWithApple,
                      variant: AppButtonVariant.dark,
                      leading: SvgPicture.asset(
                        'assets/art/apple.svg',
                        width: 22,
                        height: 22,
                      ),
                      onPressed: () => context.go('/onboarding/role'),
                    ),
                    SizedBox(height: (size.height * 0.08).clamp(16, 78)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
