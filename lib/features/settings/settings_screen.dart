import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/locale_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_chip.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/list_items.dart';
import '../../core/widgets/navigation_widgets.dart';
import '../../l10n/gen/app_localizations.dart';
import '../auth/auth_repository.dart';
import '../campus/campus_providers.dart';
import '../profile/profile_providers.dart';

/// 12 · Settings & Profile
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final type = AppTypography.of(context);
    final profile = ref.watch(profileProvider);
    final current = Localizations.localeOf(context).languageCode;

    void comingSoon() => ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.comingSoon)));

    Future<void> chooseLanguage() async {
      final code = await showOptionsSheet<String>(
        context,
        title: l10n.language,
        selected: current,
        options: [('en', l10n.english), ('ar', l10n.arabic)],
      );
      if (code != null) {
        await ref.read(localeProvider.notifier).setLocale(Locale(code));
        // Also saved with the profile, so it follows the account.
        await ref.read(profileProvider.notifier).setLocale(code);
      }
    }

    Widget row(
      AppIcon icon,
      String title,
      VoidCallback onTap, {
      String? value,
    }) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: AppListRow(
          leading: IconTile(icon),
          title: title,
          minHeight: 54,
          radius: 9,
          startPadding: 9,
          gap: 13,
          onTap: onTap,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (value != null) ...[
                Text(value, style: type.small.copyWith(color: AppColors.muted)),
                const SizedBox(width: 10),
              ],
              const AppIconView(
                AppIcon.chevron,
                size: 14,
                color: AppColors.muted,
              ),
            ],
          ),
        ),
      );
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 38, 20, 20),
          children: [
            // Account header
            Container(
              padding: const EdgeInsetsDirectional.fromSTEB(9, 9, 16, 9),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 31,
                    backgroundColor: AppColors.navy,
                    child: Text(
                      profile.initials,
                      style: type.heading.copyWith(
                        color: Colors.white,
                        fontSize: 21,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(profile.name, style: type.heading),
                        const SizedBox(height: 2),
                        Text(
                          profile.email,
                          textDirection: TextDirection.ltr,
                          style: type.caption.copyWith(color: AppColors.muted),
                        ),
                        // The E-JUST address confirmed with a code.
                        if (profile.uniEmailVerified &&
                            profile.uniEmail != null) ...[
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              if (profile.uniEmail != profile.email)
                                Text(
                                  profile.uniEmail!,
                                  textDirection: TextDirection.ltr,
                                  style: type.caption.copyWith(
                                    color: AppColors.muted,
                                  ),
                                ),
                              VerifiedChip(label: l10n.verified),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),
            row(
              AppIcon.globe,
              l10n.language,
              chooseLanguage,
              value: current == 'ar' ? l10n.arabic : l10n.english,
            ),
            row(AppIcon.bell, l10n.notifications, comingSoon),
            row(AppIcon.shield, l10n.accountSecurity, comingSoon),
            row(AppIcon.help, l10n.helpSupport, comingSoon),
            row(AppIcon.map, l10n.aboutApp, () {
              showAboutDialog(
                context: context,
                applicationName: l10n.appTitle,
                applicationVersion: '1.0.0',
              );
            }),
            const SizedBox(height: 21),
            Material(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(10),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                // The router sends the person to Welcome once signed out.
                onTap: () async {
                  await ref.read(authRepositoryProvider).signOut();
                  // Visits are kept in memory for now; don't show them to
                  // the next person who signs in on this phone.
                  ref.invalidate(visitsProvider);
                },
                child: SizedBox(
                  height: 55,
                  child: Center(
                    child: Text(
                      l10n.logOut,
                      style: type.label.copyWith(color: AppColors.danger),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
