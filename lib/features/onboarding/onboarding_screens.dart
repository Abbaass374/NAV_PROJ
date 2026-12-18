import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/list_items.dart';
import '../../core/widgets/navigation_widgets.dart';
import '../../l10n/gen/app_localizations.dart';
import '../auth/auth_messages.dart';
import '../auth/auth_repository.dart';
import '../campus/campus_data.dart';
import '../campus/campus_models.dart';
import '../profile/profile_providers.dart';
import 'onboarding_scaffold.dart';

/// 02 · Role Selection
class RoleScreen extends ConsumerWidget {
  const RoleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final type = AppTypography.of(context);
    final selected = ref.watch(profileProvider).role ?? UserRole.student;

    Future<void> choose(UserRole role) async {
      try {
        await ref.read(profileProvider.notifier).setRole(role);
        if (context.mounted) await context.push('/onboarding/profile');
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

    return OnboardingScaffold(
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

    return OnboardingScaffold(
      title: l10n.academicTitle,
      titleStyle: type.heading,
      titleTopGap: 41,
      bottom: AppButton(
        label: l10n.continueButton,
        onPressed: faculty != null && major != null
            ? () => context.push('/onboarding/uni-email')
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
