import 'package:go_router/go_router.dart';
import '../app_routes.dart';
import '../../../features/auth/presentation/pages/login_page.dart';
import '../../../features/auth/presentation/pages/otp_verification_page.dart';
import '../../../features/auth/presentation/pages/role_selection_page.dart';
import '../../../features/auth/presentation/pages/sign_up_page.dart';
import '../../../features/auth/presentation/pages/splash_page.dart';
import '../../../features/notifications/presentation/pages/permission_explanation_page.dart';
import '../../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../../features/sports_profile/presentation/pages/public_player_profile_page.dart';
import '../../../features/sports_profile/presentation/pages/sports_onboarding_page.dart';

final List<RouteBase> authRoutes = [
  GoRoute(
    path: '/',
    redirect: (context, state) => AppRoutes.home,
  ),
  GoRoute(
    path: AppRoutes.splash,
    builder: (context, state) => const SplashPage(),
  ),
  GoRoute(
    path: AppRoutes.onboarding,
    builder: (context, state) {
      final stepStr = state.uri.queryParameters['step'];
      final initial = stepStr != null ? (int.tryParse(stepStr) ?? 1) - 1 : 0;
      return OnboardingPage(initialPage: initial.clamp(0, 2));
    },
  ),
  GoRoute(
    path: AppRoutes.login,
    builder: (context, state) => const LoginPage(),
  ),
  GoRoute(
    path: AppRoutes.signUp,
    builder: (context, state) => const SignUpPage(),
  ),
  GoRoute(
    path: AppRoutes.otp,
    builder: (context, state) {
      final phone = state.extra as String?;
      return OtpVerificationPage(phone: phone);
    },
  ),
  GoRoute(
    path: AppRoutes.profileSetup,
    builder: (context, state) => const RoleSelectionPage(),
  ),
  GoRoute(
    path: AppRoutes.sportsOnboarding,
    builder: (context, state) => const SportsOnboardingPage(),
  ),
  GoRoute(
    path: AppRoutes.publicPlayerProfile,
    builder: (context, state) {
      final id = state.pathParameters['id'] ?? 'user_a';
      return PublicPlayerProfilePage(playerId: id);
    },
  ),
  GoRoute(
    path: AppRoutes.roleSelection,
    builder: (context, state) {
      final extraMap = state.extra as Map<String, dynamic>?;
      return RoleSelectionPage(profileData: extraMap);
    },
  ),
  GoRoute(
    path: AppRoutes.permissionExplanation,
    builder: (context, state) => const PermissionExplanationPage(),
  ),
];
