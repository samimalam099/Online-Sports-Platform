import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/providers/core_providers.dart';
import '../../core/utils/navigation_utils.dart';
import '../../features/auth/domain/entities/user_role.dart';
import '../../features/auth/presentation/providers/auth_notifier.dart';
import '../../features/auth/presentation/providers/auth_state.dart';
import 'app_routes.dart';
import 'routes/academy_routes.dart';
import 'routes/app_feature_routes.dart';
import 'routes/auth_routes.dart';
import 'routes/ground_routes.dart';
import 'routes/partner_routes.dart';
import 'routes/payment_routes.dart';
import 'routes/shell_routes.dart';
import 'routes/tournament_routes.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

String defaultRouteForRole(UserRole role) {
  switch (role) {
    case UserRole.player:
    case UserRole.captain:
      return AppRoutes.home;
    case UserRole.coach:
      return AppRoutes.coachDashboard;
    case UserRole.academyOwner:
      return AppRoutes.academyDashboard;
    case UserRole.groundOwner:
      return AppRoutes.groundOwnerDashboard;
    case UserRole.organizer:
      return AppRoutes.organizerDashboard;
    case UserRole.seller:
      return AppRoutes.sellerDashboard;
    case UserRole.admin:
      return AppRoutes.admin;
  }
}

const Set<String> _coachManagementRoutes = {
  AppRoutes.coachDashboard,
  AppRoutes.coachAvailability,
  AppRoutes.coachNotes,
  AppRoutes.coachEarnings,
  AppRoutes.coachManagementDashboard,
};

const Set<String> _academyManagementRoutes = {
  AppRoutes.academyDashboard,
  AppRoutes.academyOwnerDashboard,
  AppRoutes.academyAdminDashboard,
  AppRoutes.academyPlayers,
  AppRoutes.academyBatches,
  AppRoutes.academyAttendance,
};

const Set<String> _groundOwnerManagementRoutes = {
  AppRoutes.groundOwnerDashboard,
  AppRoutes.venueOwnerDashboard,
  '/grounds/add',
};

const Set<String> _sellerManagementRoutes = {
  AppRoutes.sellerDashboard,
  AppRoutes.sellerProducts,
  AppRoutes.sellerInventory,
  AppRoutes.sellerOrders,
};

const Set<String> _organizerManagementRoutes = {
  AppRoutes.organizerDashboard,
  AppRoutes.organizerGroundsAcademies,
  AppRoutes.organizerEvents,
  AppRoutes.organizerEventsCreate,
  AppRoutes.organizerTeams,
  AppRoutes.organizerPlayers,
  AppRoutes.organizerMatches,
  AppRoutes.organizerRules,
  AppRoutes.organizerSettings,
  AppRoutes.organizerRegistrations,
  AppRoutes.organizerTournamentDashboard,
  AppRoutes.rescheduleApproval,
  AppRoutes.createTournamentDetail,
};

String? unauthorizedRoleRedirect({
  required String loc,
  required UserRole role,
}) {
  if (loc == AppRoutes.admin || loc.startsWith('${AppRoutes.admin}/')) {
    return role == UserRole.admin ? null : defaultRouteForRole(role);
  }
  if (_coachManagementRoutes.contains(loc)) {
    return (role == UserRole.coach || role == UserRole.admin)
        ? null
        : defaultRouteForRole(role);
  }
  if (_academyManagementRoutes.contains(loc)) {
    return (role == UserRole.academyOwner || role == UserRole.admin)
        ? null
        : defaultRouteForRole(role);
  }
  if (_groundOwnerManagementRoutes.contains(loc) ||
      (loc.startsWith('/grounds/') && loc.endsWith('/edit'))) {
    return (role == UserRole.groundOwner || role == UserRole.admin)
        ? null
        : defaultRouteForRole(role);
  }
  if (_sellerManagementRoutes.contains(loc)) {
    return (role == UserRole.seller || role == UserRole.admin)
        ? null
        : defaultRouteForRole(role);
  }
  if (loc == AppRoutes.partnerEarnings &&
      (role == UserRole.player || role == UserRole.captain)) {
    return defaultRouteForRole(role);
  }
  if (_organizerManagementRoutes.contains(loc) ||
      (loc.startsWith('/matches/') &&
          (loc.endsWith('/score') || loc.endsWith('/officials')))) {
    return (role == UserRole.organizer || role == UserRole.admin)
        ? null
        : defaultRouteForRole(role);
  }
  // Enforce strict boundary: Non-player roles cannot access player home shell without switching active role
  if ((loc == AppRoutes.home || loc == AppRoutes.player) &&
      role != UserRole.player &&
      role != UserRole.captain) {
    return defaultRouteForRole(role);
  }
  return null;
}

class RouterNotifier extends ChangeNotifier {
  final Ref _ref;
  RouterNotifier(this._ref) {
    _ref.listen<AuthState>(
      authNotifierProvider,
      (_, __) => notifyListeners(),
    );
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final routerNotifier = RouterNotifier(ref);
  final storageService = ref.watch(storageServiceProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    refreshListenable: routerNotifier,
    initialLocation: AppRoutes.splash,
    redirect: (context, state) {
      final authState = ref.read(authNotifierProvider);
      final loc = state.matchedLocation;
      final onboardingDone =
          storageService.getBool(AppConstants.onboardingCompletedKey) ?? false;

      final isAuthFlow = loc == AppRoutes.splash ||
          loc == AppRoutes.onboarding ||
          loc == AppRoutes.login ||
          loc == AppRoutes.signUp ||
          loc == AppRoutes.otp ||
          loc == AppRoutes.profileSetup ||
          loc == AppRoutes.roleSelection ||
          loc == AppRoutes.organizerLogin ||
          loc == AppRoutes.organizerSignup;

      // Dedicated Security Check for Organizer Routes (/organizer/*)
      if (loc.startsWith('/organizer/')) {
        final isAuthOrgRoute = loc == AppRoutes.organizerLogin ||
            loc == AppRoutes.organizerSignup ||
            loc == AppRoutes.organizerForgotPassword;

        if (authState is! Authenticated && !isAuthOrgRoute) {
          return AppRoutes.organizerLogin;
        }
      }

      switch (authState) {
        case AuthInitial():
          return loc == AppRoutes.splash ? null : AppRoutes.splash;

        case Unauthenticated() || AuthError():
          if (!onboardingDone) {
            return loc == AppRoutes.onboarding ? null : AppRoutes.onboarding;
          }
          if (loc != AppRoutes.login &&
              loc != AppRoutes.signUp &&
              loc != AppRoutes.onboarding &&
              loc != AppRoutes.organizerLogin &&
              loc != AppRoutes.organizerSignup &&
              loc != AppRoutes.organizerForgotPassword) {
            return AppRoutes.login;
          }
          return null;

        case OtpSent():
          return loc == AppRoutes.otp ? null : AppRoutes.otp;

        case ProfileIncomplete():
          return loc == AppRoutes.roleSelection
              ? null
              : AppRoutes.roleSelection;

        case Authenticated(activeRole: final role):
          if (isAuthFlow) {
            return defaultRouteForRole(role);
          }
          if (loc == AppRoutes.academyOwnerDashboard &&
              (role == UserRole.academyOwner || role == UserRole.admin)) {
            return AppRoutes.academyDashboard;
          }
          final unauthorizedRedirect =
              unauthorizedRoleRedirect(loc: loc, role: role);
          if (unauthorizedRedirect != null) {
            return unauthorizedRedirect;
          }
          return null;

        case Authenticating():
          return null;
      }
    },
    errorBuilder: (context, state) {
      return Scaffold(
        appBar: AppBar(
          leading: const AppBackButton(fallbackRoute: AppRoutes.home),
          title: const Text('Page Not Found'),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline_rounded,
                    size: 64, color: AppColors.error),
                const SizedBox(height: 16),
                const Text(
                  'Page Not Found',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'The path "${state.uri.path}" could not be found.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () =>
                          context.safePop(fallback: AppRoutes.home),
                      icon: const Icon(Icons.arrow_back_rounded),
                      label: const Text('Go Back'),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: () => context.go(AppRoutes.home),
                      icon: const Icon(Icons.home_rounded),
                      label: const Text('Home'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
    routes: [
      ...authRoutes,
      appShellRoute,
      ...groundRoutes,
      ...academyRoutes,
      ...tournamentRoutes,
      ...partnerRoutes,
      ...paymentRoutes,
      ...appFeatureRoutes,
    ],
  );
});
