import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/widgets/app_icon.dart';
import '../core/widgets/navigation_widgets.dart';
import '../features/auth/auth_repository.dart';
import '../features/auth/sign_in_screen.dart';
import '../features/auth/sign_up_screen.dart';
import '../features/auth/welcome_screen.dart';
import '../features/building/building_screen.dart';
import '../features/history/history_screen.dart';
import '../features/home/home_screen.dart';
import '../features/navigation/navigate_screen.dart';
import '../features/onboarding/onboarding_screens.dart';
import '../features/onboarding/profile_details_screen.dart';
import '../features/onboarding/uni_email_screen.dart';
import '../features/place/place_screen.dart';
import '../features/profile/profile_providers.dart';
import '../features/qr/qr_entry_screen.dart';
import '../features/qr/scan_screen.dart';
import '../features/search/search_screen.dart';
import '../features/settings/settings_screen.dart';
import '../l10n/gen/app_localizations.dart';
import 'auth_redirect.dart';
import 'splash_screen.dart';

/// App routes. A redirect keeps people on the right side of sign-in:
/// signed out → /welcome, not onboarded → the next onboarding step,
/// still loading → /splash (see auth_redirect.dart).
final routerProvider = Provider<GoRouter>((ref) {
  // Re-run the redirect whenever the account or its profile changes.
  final refresh = ValueNotifier<int>(0);
  ref.onDispose(refresh.dispose);
  ref.listen(authStateProvider, (_, _) => refresh.value++);
  ref.listen(profileDocProvider, (_, _) => refresh.value++);

  final router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authStateProvider);
      final user = auth.value;
      final profile = ref.read(profileDocProvider);
      return authRedirect(
        // An auth error counts as signed out rather than loading forever.
        loading: !auth.hasValue && !auth.hasError,
        user: user,
        // While the profile reloads (another account), don't use the old one.
        profile: user == null || profile.isLoading ? null : profile.value,
        location: state.matchedLocation,
      );
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      // 01–04: sign-in and onboarding
      GoRoute(path: '/welcome', builder: (_, _) => const WelcomeScreen()),
      GoRoute(path: '/sign-up', builder: (_, _) => const SignUpScreen()),
      GoRoute(path: '/sign-in', builder: (_, _) => const SignInScreen()),
      GoRoute(path: '/onboarding/role', builder: (_, _) => const RoleScreen()),
      GoRoute(
        path: '/onboarding/profile',
        builder: (_, _) => const ProfileDetailsScreen(),
      ),
      GoRoute(
        path: '/onboarding/academic',
        builder: (_, _) => const AcademicScreen(),
      ),
      GoRoute(
        path: '/onboarding/uni-email',
        builder: (_, _) => const UniEmailScreen(),
      ),
      // 05, 06, 11, 12: the tabs
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => _TabShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/home', builder: (_, _) => const HomeScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/search', builder: (_, _) => const SearchScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/history',
                builder: (_, _) => const HistoryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (_, _) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
      // 07: place details and entrance choice
      GoRoute(
        path: '/place/:code',
        builder: (_, state) => PlaceScreen(code: state.pathParameters['code']!),
      ),
      // 08: walking route
      GoRoute(
        path: '/navigate/:code',
        builder: (_, state) => NavigateScreen(
          placeCode: state.pathParameters['code']!,
          entranceCode: state.uri.queryParameters['entrance'],
        ),
      ),
      // 09: QR scanner
      GoRoute(
        path: '/scan',
        builder: (_, state) => ScanScreen(
          buildingCode: state.uri.queryParameters['building'],
          entranceCode: state.uri.queryParameters['entrance'],
        ),
      ),
      // 10: building directory
      GoRoute(
        path: '/building/:code',
        builder: (_, state) => BuildingScreen(
          code: state.pathParameters['code']!,
          verified: state.uri.queryParameters['verified'] == '1',
        ),
      ),
      // QR / universal-link target: https://<domain>/b/{building}/e/{entrance}
      GoRoute(
        path: '/b/:building/e/:entrance',
        builder: (_, state) => QrEntryScreen(
          buildingCode: state.pathParameters['building']!,
          entranceCode: state.pathParameters['entrance']!,
        ),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

class _TabShell extends StatelessWidget {
  const _TabShell({required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: shell,
      bottomNavigationBar: AppTabBar(
        currentIndex: shell.currentIndex,
        onTap: (i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex),
        items: [
          AppTabItem(AppIcon.home, l10n.tabHome),
          AppTabItem(AppIcon.search, l10n.tabSearch),
          AppTabItem(AppIcon.history, l10n.tabHistory),
          AppTabItem(AppIcon.profile, l10n.tabProfile),
        ],
      ),
    );
  }
}
