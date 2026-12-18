import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_button.dart';
import '../../l10n/gen/app_localizations.dart';
import 'auth_failure.dart';
import 'auth_messages.dart';
import 'auth_repository.dart';
import 'auth_widgets.dart';

/// 01 · Welcome & Sign In
///
/// Signing in doesn't navigate by itself: once the account changes, the
/// router's redirect moves the person on (to onboarding or home).
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  bool _googleLoading = false;

  Future<void> _continueWithGoogle() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _googleLoading = true);
    try {
      await ref.read(authRepositoryProvider).signInWithGoogle();
    } on AuthException catch (e) {
      if (mounted) showMessage(context, l10n.authFailureMessage(e.failure));
    } finally {
      if (mounted) setState(() => _googleLoading = false);
    }
  }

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
                    AppButton(
                      label: l10n.continueWithGoogle,
                      variant: AppButtonVariant.white,
                      loading: _googleLoading,
                      leading: SvgPicture.asset(
                        'assets/art/google.svg',
                        width: 22,
                        height: 22,
                      ),
                      onPressed: _continueWithGoogle,
                    ),
                    // Sign in with Apple needs the paid Apple Developer
                    // account, so it's left out of the demo.
                    const SizedBox(height: 14),
                    AppButton(
                      label: l10n.signUpWithEmail,
                      variant: AppButtonVariant.secondary,
                      onPressed: _googleLoading
                          ? null
                          : () => context.push('/sign-up'),
                    ),
                    const SizedBox(height: 10),
                    AuthSwitchPrompt(
                      prompt: l10n.haveAccountPrompt,
                      action: l10n.signInLink,
                      onTap: _googleLoading
                          ? null
                          : () => context.push('/sign-in'),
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
