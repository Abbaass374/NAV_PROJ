import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_chip.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/list_items.dart';
import '../../l10n/gen/app_localizations.dart';
import '../auth/auth_messages.dart';
import '../auth/validators.dart';
import '../profile/profile_providers.dart';
import '../profile/uni_email_repository.dart';
import 'onboarding_scaffold.dart';

/// Onboarding · Verify your university email (students and staff, last
/// step). Type an @ejust.edu.eg address → a 6-digit code is emailed →
/// type the code → verified. "Skip for now" finishes onboarding without it.
class UniEmailScreen extends ConsumerStatefulWidget {
  const UniEmailScreen({super.key});

  /// How long "Resend code" waits; the server enforces the same.
  static const resendCooldown = Duration(seconds: 30);

  static const codeLength = 6;

  @override
  ConsumerState<UniEmailScreen> createState() => _UniEmailScreenState();
}

class _UniEmailScreenState extends ConsumerState<UniEmailScreen> {
  // Pre-filled when the account itself is an E-JUST address.
  late final _email = TextEditingController(
    text: _initialEmail(ref.read(profileProvider).email),
  );
  final _code = TextEditingController();

  /// The address the code went to; null while still choosing one.
  String? _sentTo;

  bool _sending = false;
  bool _verifying = false;
  bool _finishing = false;
  bool _emailSubmitted = false;

  /// Errors only the server can know, shown under the fields.
  String? _emailServerError;
  String? _codeError;

  bool _canResend = false;
  Timer? _resendTimer;

  static String _initialEmail(String accountEmail) =>
      isUniversityEmail(accountEmail) ? accountEmail : '';

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _resendTimer?.cancel();
    super.dispose();
  }

  bool get _busy => _sending || _verifying || _finishing;

  void _startResendCooldown() {
    _canResend = false;
    _resendTimer?.cancel();
    _resendTimer = Timer(UniEmailScreen.resendCooldown, () {
      if (mounted) setState(() => _canResend = true);
    });
  }

  Future<void> _send({bool resend = false}) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _emailSubmitted = true;
      _emailServerError = null;
    });
    final email = resend ? _sentTo! : _email.text.trim().toLowerCase();
    if (!resend && validateUniversityEmail(email) != null) return;

    setState(() => _sending = true);
    try {
      await ref.read(uniEmailRepositoryProvider).sendCode(email);
      if (!mounted) return;
      setState(() {
        _sentTo = email;
        _codeError = null;
        _code.clear();
        _startResendCooldown();
      });
      // The first send changes the screen, which says where the code went.
      if (resend) showMessage(context, l10n.codeSent);
    } on UniEmailException catch (e) {
      if (!mounted) return;
      final message = l10n.uniEmailFailureMessage(e);
      switch (e.failure) {
        case UniEmailFailure.notUniversityEmail || UniEmailFailure.emailTaken
            when !resend:
          setState(() => _emailServerError = message);
        case UniEmailFailure.alreadyVerified:
          break; // The profile shows it as verified by itself.
        default:
          showMessage(context, message);
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _verify() async {
    final l10n = AppLocalizations.of(context);
    final code = _code.text.trim();
    if (code.length != UniEmailScreen.codeLength) return;
    setState(() {
      _verifying = true;
      _codeError = null;
    });
    try {
      await ref.read(uniEmailRepositoryProvider).verifyCode(code);
      // The server marks the profile verified; the screen follows it.
    } on UniEmailException catch (e) {
      if (!mounted) return;
      final message = l10n.uniEmailFailureMessage(e);
      switch (e.failure) {
        case UniEmailFailure.wrongCode ||
            UniEmailFailure.codeExpired ||
            UniEmailFailure.noCode ||
            UniEmailFailure.tooManyTries:
          setState(() => _codeError = message);
          // An expired or used-up code can be replaced right away.
          if (e.failure != UniEmailFailure.wrongCode) {
            setState(() => _canResend = true);
          }
        case UniEmailFailure.alreadyVerified:
          break;
        default:
          showMessage(context, message);
      }
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
  }

  void _changeEmail() => setState(() {
    _sentTo = null;
    _code.clear();
    _codeError = null;
    _resendTimer?.cancel();
  });

  /// Ends onboarding; the router then moves on to home.
  Future<void> _finish() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _finishing = true);
    try {
      await ref.read(profileProvider.notifier).completeOnboarding();
    } on Object {
      if (mounted) {
        setState(() => _finishing = false);
        showMessage(context, l10n.saveFailed);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = AppTypography.of(context);
    final profile = ref.watch(profileProvider);

    Widget emailText(String email) => Text(
      email,
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
      style: type.section,
    );

    final skip = TextButton(
      onPressed: _busy ? null : _finish,
      style: TextButton.styleFrom(foregroundColor: AppColors.muted),
      child: Text(
        l10n.skipForNow,
        style: type.label.copyWith(color: AppColors.muted),
      ),
    );

    // Verified (by the server, seen through the live profile).
    if (profile.uniEmailVerified) {
      return OnboardingScaffold(
        title: l10n.verifyEmailTitle,
        titleStyle: type.heading,
        titleTopGap: 41,
        bottom: AppButton(
          label: l10n.continueButton,
          loading: _finishing,
          onPressed: _finish,
        ),
        children: [
          const SizedBox(height: 72),
          const Center(child: _MailIllustration(verified: true)),
          const SizedBox(height: 25),
          emailText(profile.uniEmail ?? _sentTo ?? ''),
          const SizedBox(height: 17),
          Center(child: VerifiedChip(label: l10n.verified)),
        ],
      );
    }

    final sentTo = _sentTo;

    // Step 1: choose the address.
    if (sentTo == null) {
      final fieldError = _emailSubmitted
          ? l10n.fieldErrorMessage(validateUniversityEmail(_email.text)) ??
                _emailServerError
          : null;
      return OnboardingScaffold(
        title: l10n.verifyEmailTitle,
        titleStyle: type.heading,
        titleTopGap: 41,
        instructions: l10n.verifyEmailInstructions,
        bottom: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppButton(
              label: l10n.sendCode,
              loading: _sending,
              onPressed: _busy ? null : _send,
            ),
            const SizedBox(height: 4),
            skip,
          ],
        ),
        children: [
          const SizedBox(height: 40),
          const Center(child: _MailIllustration(verified: false)),
          const SizedBox(height: 32),
          AppTextField(
            label: l10n.uniEmailLabel,
            controller: _email,
            hintText: l10n.uniEmailHint,
            errorText: fieldError,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            textInputAction: TextInputAction.send,
            forceLtr: true,
            onChanged: (_) => setState(() => _emailServerError = null),
            onSubmitted: (_) => _busy ? null : _send(),
          ),
        ],
      );
    }

    // Step 2: type the code.
    final codeComplete = _code.text.length == UniEmailScreen.codeLength;
    return OnboardingScaffold(
      title: l10n.verifyEmailTitle,
      titleStyle: type.heading,
      titleTopGap: 41,
      onBack: _busy ? () {} : _changeEmail,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppButton(
            label: l10n.verifyCodeButton,
            loading: _verifying,
            onPressed: codeComplete && !_busy ? _verify : null,
          ),
          const SizedBox(height: 12),
          AppButton(
            label: l10n.resendCode,
            variant: AppButtonVariant.secondary,
            loading: _sending,
            onPressed: _canResend && !_busy ? () => _send(resend: true) : null,
          ),
          const SizedBox(height: 4),
          skip,
        ],
      ),
      children: [
        const SizedBox(height: 40),
        const Center(child: _MailIllustration(verified: false)),
        const SizedBox(height: 25),
        Text(
          l10n.codeSentTo,
          textAlign: TextAlign.center,
          style: type.body.copyWith(color: AppColors.muted),
        ),
        const SizedBox(height: 6),
        emailText(sentTo),
        Center(
          child: TextButton(
            onPressed: _busy ? null : _changeEmail,
            child: Text(
              l10n.changeEmail,
              style: type.small.copyWith(color: AppColors.orange),
            ),
          ),
        ),
        const SizedBox(height: 12),
        AppTextField(
          label: l10n.codeLabel,
          controller: _code,
          errorText: _codeError,
          keyboardType: TextInputType.number,
          autofillHints: const [AutofillHints.oneTimeCode],
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(UniEmailScreen.codeLength),
          ],
          textInputAction: TextInputAction.done,
          forceLtr: true,
          autofocus: true,
          onChanged: (_) => setState(() => _codeError = null),
          onSubmitted: (_) => codeComplete && !_busy ? _verify() : null,
        ),
        const SizedBox(height: 14),
        Text(
          l10n.codeHelp,
          textAlign: TextAlign.center,
          style: type.small.copyWith(color: AppColors.muted),
        ),
      ],
    );
  }
}

class _MailIllustration extends StatelessWidget {
  const _MailIllustration({required this.verified});

  /// Shows the green check badge.
  final bool verified;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 90,
      height: 90,
      child: Stack(
        textDirection: TextDirection.ltr,
        children: [
          Container(
            decoration: const BoxDecoration(
              color: AppColors.subtle,
              shape: BoxShape.circle,
            ),
          ),
          const Positioned(
            left: 17,
            top: 19,
            child: AppIconView(AppIcon.mail, size: 54),
          ),
          if (verified)
            const Positioned(left: 51, top: 13, child: CheckBadge(size: 25)),
        ],
      ),
    );
  }
}
