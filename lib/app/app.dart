import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_theme.dart';
import '../l10n/gen/app_localizations.dart';
import 'locale_provider.dart';
import 'router.dart';

class CampusNavApp extends ConsumerWidget {
  const CampusNavApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      routerConfig: ref.watch(routerProvider),
      // Switching to Arabic flips the whole app to right-to-left immediately.
      locale: ref.watch(localeProvider),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: AppTheme.light('en'),
      // The type scale depends on the resolved language (Inter for English,
      // Noto Sans Arabic for Arabic), so the theme is picked here, below
      // Localizations, where the final locale is known.
      builder: (context, child) => Theme(
        data: AppTheme.light(Localizations.localeOf(context).languageCode),
        child: child!,
      ),
      debugShowCheckedModeBanner: false,
    );
  }
}
