import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_chip.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/list_items.dart';
import '../../core/widgets/navigation_widgets.dart';
import '../../l10n/gen/app_localizations.dart';
import '../auth/auth_failure.dart';
import '../auth/auth_messages.dart';
import '../auth/auth_repository.dart';
import '../auth/auth_user.dart';
import '../campus/campus_data.dart';
import '../campus/campus_models.dart';
import '../profile/profile_providers.dart';

/// Shared frame for the onboarding steps: back chevron, large title,
/// optional instructions, content and a button pinned to the bottom.
class _OnboardingScaffold extends StatelessWidget {
  const _OnboardingScaffold({
    required this.title,
    required this.titleStyle,
    required this.children,
    this.instructions,
    this.bottom,
    this.titleTopGap = 31,
    this.onBack,
  });

  final String title;
  final TextStyle titleStyle;
  final String? instructions;
  final List<Widget> children;
  final Widget? bottom;
  final double titleTopGap;

  /// Replaces the default back action (pop, else the previous step).
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final type = AppTypography.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 8, top: 2),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: PlainBackButton(
                    onPressed:
                        onBack ??
                        () => context.canPop()
                            ? context.pop()
                            : context.go('/onboarding/role'),
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(height: titleTopGap),
                      Text(title, style: titleStyle),
                      if (instructions != null) ...[
                        const SizedBox(height: 11),
                        Text(
                          instructions!,
                          style: type.body.copyWith(color: AppColors.muted),
                        ),
                      ],
                      ...children,
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
              if (bottom != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                  child: bottom,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 02 · Role Selection
class RoleScreen extends ConsumerWidget {
  const RoleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final type = AppTypography.of(context);
    final selected = ref.watch(profileProvider).role ?? UserRole.student;

    Future<void> choose(UserRole role) async {
      final profile = ref.read(profileProvider.notifier);
      try {
        await profile.setRole(role);
        // Visitors skip the academic and email steps: they're done. The
        // router then moves them to home.
        if (role == UserRole.visitor) {
          await profile.completeOnboarding();
        } else if (context.mounted) {
          await context.push('/onboarding/academic');
        }
      } on Object {
        if (context.mounted) showMessage(context, l10n.saveFailed);
      }
    }

    final roles = [
      (
        UserRole.student,
        AppIcon.student,
        AppColors.orangeTint,
        l10n.roleStudent,
        l10n.roleStudentDescription,
      ),
      (
        UserRole.staff,
        AppIcon.staff,
        AppColors.blueTint,
        l10n.roleStaff,
        l10n.roleStaffDescription,
      ),
      (
        UserRole.visitor,
        AppIcon.profile,
        AppColors.subtle,
        l10n.roleVisitor,
        l10n.roleVisitorDescription,
      ),
    ];

    return _OnboardingScaffold(
      // First step: there's nothing before it, so back means sign out.
      onBack: () => ref.read(authRepositoryProvider).signOut(),
      title: l10n.roleQuestion,
      titleStyle: type.title,
      instructions: l10n.roleInstructions,
      children: [
        const SizedBox(height: 41),
        for (final (role, icon, tint, title, description) in roles) ...[
          _RoleCard(
            icon: icon,
            tint: tint,
            title: title,
            description: description,
            selected: role == selected,
            onTap: () => choose(role),
          ),
          const SizedBox(height: 15),
        ],
      ],
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.icon,
    required this.tint,
    required this.title,
    required this.description,
    required this.selected,
    required this.onTap,
  });

  final AppIcon icon;
  final Color tint;
  final String title;
  final String description;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = AppTypography.of(context);
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? AppColors.selectedSurface : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(13),
          side: BorderSide(
            color: selected ? AppColors.orange : AppColors.border,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 128),
            padding: const EdgeInsetsDirectional.fromSTEB(15, 20, 15, 20),
            child: Row(
              children: [
                IconTile(icon, background: tint),
                const SizedBox(width: 22),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title, style: type.heading),
                      const SizedBox(height: 6),
                      Text(
                        description,
                        style: type.small.copyWith(color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                AppIconView(
                  AppIcon.chevron,
                  size: 14,
                  color: selected ? AppColors.orange : AppColors.muted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 03 · Academic Onboarding
class AcademicScreen extends ConsumerWidget {
  const AcademicScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final type = AppTypography.of(context);
    final profile = ref.watch(profileProvider);
    final controller = ref.read(profileProvider.notifier);
    final lang = Localizations.localeOf(context).languageCode;

    Faculty? faculty;
    for (final f in CampusData.faculties) {
      if (f.code == profile.facultyCode) faculty = f;
    }
    Major? major;
    for (final m in faculty?.majors ?? const <Major>[]) {
      if (m.code == profile.majorCode) major = m;
    }
    final year = profile.studyYear;

    return _OnboardingScaffold(
      title: l10n.academicTitle,
      titleStyle: type.heading,
      titleTopGap: 41,
      bottom: AppButton(
        label: l10n.continueButton,
        onPressed: faculty != null && major != null
            ? () async {
                // Google has already verified the address, so Google
                // accounts finish here; email accounts verify it next.
                if (profile.method == SignInMethod.password) {
                  await context.push('/onboarding/email');
                  return;
                }
                try {
                  await controller.completeOnboarding();
                } on Object {
                  if (context.mounted) showMessage(context, l10n.saveFailed);
                }
              }
            : null,
      ),
      children: [
        const SizedBox(height: 57),
        SelectField(
          title: l10n.faculty,
          value: faculty?.name.resolve(lang) ?? l10n.selectPlaceholder,
          onTap: () async {
            final code = await showOptionsSheet<String>(
              context,
              title: l10n.faculty,
              selected: faculty?.code,
              options: [
                for (final f in CampusData.faculties)
                  (f.code, f.name.resolve(lang)),
              ],
            );
            if (code != null) controller.setFaculty(code);
          },
        ),
        const SizedBox(height: 51),
        SelectField(
          title: l10n.major,
          value: major?.name.resolve(lang) ?? l10n.selectPlaceholder,
          // The major list depends on the faculty.
          onTap: faculty == null
              ? null
              : () async {
                  final code = await showOptionsSheet<String>(
                    context,
                    title: l10n.major,
                    selected: major?.code,
                    options: [
                      for (final m in faculty!.majors)
                        (m.code, m.name.resolve(lang)),
                    ],
                  );
                  if (code != null) controller.setMajor(code);
                },
        ),
        const SizedBox(height: 51),
        SelectField(
          title: l10n.studyYear,
          value: year == null
              ? l10n.selectPlaceholder
              : l10n.studyYearValue('$year'),
          onTap: () async {
            final picked = await showOptionsSheet<int>(
              context,
              title: l10n.studyYear,
              selected: year,
              options: [
                for (final y in CampusData.studyYears)
                  (y, l10n.studyYearValue('$y')),
              ],
            );
            if (picked != null) controller.setStudyYear(picked);
          },
        ),
      ],
    );
  }
}

/// 04 · Email Verification (email-and-password accounts only)
///
/// Not verified yet: says where the link went, and offers "I've verified
/// it" (asks Firebase again), "Resend email" and "Skip for now".
/// Verified: the design's verified state and Continue.
class EmailVerificationScreen extends ConsumerStatefulWidget {
  const EmailVerificationScreen({super.key});

  /// How long "Resend email" waits after an email was sent.
  static const resendCooldown = Duration(seconds: 30);

  @override
  ConsumerState<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState
    extends ConsumerState<EmailVerificationScreen> {
  late bool _verified =
      ref.read(authRepositoryProvider).currentUser?.emailVerified ?? false;
  bool _checking = false;
  bool _finishing = false;

  // The sign-up just sent an email, so resending waits a little.
  bool _canResend = false;
  Timer? _resendTimer;

  @override
  void initState() {
    super.initState();
    _startResendCooldown();
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    super.dispose();
  }

  void _startResendCooldown() {
    _canResend = false;
    _resendTimer?.cancel();
    _resendTimer = Timer(EmailVerificationScreen.resendCooldown, () {
      if (mounted) setState(() => _canResend = true);
    });
  }

  Future<void> _checkVerified() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _checking = true);
    try {
      final verified = await ref
          .read(authRepositoryProvider)
          .reloadEmailVerified();
      if (!mounted) return;
      setState(() => _verified = verified);
      if (!verified) showMessage(context, l10n.notVerifiedYet);
    } on AuthException catch (e) {
      if (mounted) showMessage(context, l10n.authFailureMessage(e.failure));
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _resend() async {
    final l10n = AppLocalizations.of(context);
    setState(_startResendCooldown);
    try {
      await ref.read(authRepositoryProvider).sendEmailVerification();
      if (mounted) showMessage(context, l10n.verificationEmailSent);
    } on AuthException catch (e) {
      if (mounted) showMessage(context, l10n.authFailureMessage(e.failure));
    }
  }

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
    final email =
        ref.watch(authStateProvider).value?.email ??
        ref.watch(profileProvider).email;

    final emailText = Text(
      email,
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
      style: type.section,
    );

    if (_verified) {
      return _OnboardingScaffold(
        title: l10n.verifyEmailTitle,
        titleStyle: type.heading,
        titleTopGap: 41,
        instructions: l10n.verifyEmailInstructions,
        bottom: AppButton(
          label: l10n.continueButton,
          loading: _finishing,
          onPressed: _finish,
        ),
        children: [
          const SizedBox(height: 72),
          const Center(child: _VerifiedMailIllustration(verified: true)),
          const SizedBox(height: 25),
          emailText,
          const SizedBox(height: 17),
          Center(child: VerifiedChip(label: l10n.verified)),
        ],
      );
    }

    return _OnboardingScaffold(
      title: l10n.verifyEmailTitle,
      titleStyle: type.heading,
      titleTopGap: 41,
      instructions: l10n.verifyEmailInstructions,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppButton(
            label: l10n.iVerifiedButton,
            loading: _checking,
            onPressed: _finishing ? null : _checkVerified,
          ),
          const SizedBox(height: 12),
          AppButton(
            label: l10n.resendEmail,
            variant: AppButtonVariant.secondary,
            onPressed: _canResend && !_finishing ? _resend : null,
          ),
          const SizedBox(height: 4),
          TextButton(
            onPressed: _finishing || _checking ? null : _finish,
            style: TextButton.styleFrom(foregroundColor: AppColors.muted),
            child: Text(
              l10n.skipForNow,
              style: type.label.copyWith(color: AppColors.muted),
            ),
          ),
        ],
      ),
      children: [
        const SizedBox(height: 48),
        const Center(child: _VerifiedMailIllustration(verified: false)),
        const SizedBox(height: 25),
        Text(
          l10n.verifyEmailSentTo,
          textAlign: TextAlign.center,
          style: type.body.copyWith(color: AppColors.muted),
        ),
        const SizedBox(height: 6),
        emailText,
        const SizedBox(height: 17),
        Text(
          l10n.verifyEmailCheckInbox,
          textAlign: TextAlign.center,
          style: type.small.copyWith(color: AppColors.muted),
        ),
      ],
    );
  }
}

class _VerifiedMailIllustration extends StatelessWidget {
  const _VerifiedMailIllustration({required this.verified});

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
