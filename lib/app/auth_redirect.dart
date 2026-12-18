import '../features/auth/auth_user.dart';
import '../features/campus/campus_models.dart';
import '../features/profile/user_profile.dart';

/// Pages a signed-out person may see.
const signedOutPaths = {'/welcome', '/sign-up', '/sign-in'};

/// Where the router should send the person, or null to stay on [location].
///
/// - [loading]: the sign-in state isn't known yet (app just started).
/// - [profile]: null while the signed-in user's profile is still loading
///   or being created.
String? authRedirect({
  required bool loading,
  required AuthUser? user,
  required UserProfile? profile,
  required String location,
}) {
  final onSplash = location == '/splash';
  final onSignedOutPage = signedOutPaths.contains(location);
  final onOnboarding = location.startsWith('/onboarding/');

  if (loading) return onSplash ? null : '/splash';

  if (user == null) return onSignedOutPage ? null : '/welcome';

  if (profile == null) return onSplash ? null : '/splash';

  if (!profile.onboardingComplete) {
    return onOnboarding ? null : nextOnboardingStep(user, profile);
  }

  if (onSplash || onSignedOutPage || onOnboarding) return '/home';
  return null;
}

/// The onboarding page to resume at for someone who hasn't finished it.
String nextOnboardingStep(AuthUser user, UserProfile profile) {
  final role = profile.role;
  // Visitors finish on the role page; if saving that failed, they redo it.
  if (role == null || role == UserRole.visitor) return '/onboarding/role';
  if (profile.facultyCode == null || profile.majorCode == null) {
    return '/onboarding/academic';
  }
  // Google accounts skip the email step: they finish on the academic page.
  if (user.method == SignInMethod.google) return '/onboarding/academic';
  return '/onboarding/email';
}
