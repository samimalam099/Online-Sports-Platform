import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../app_routes.dart';
import '../../../features/auth/presentation/providers/auth_notifier.dart';
import '../../../features/academies/presentation/pages/academy_admin_dashboard_page.dart';
import '../../../features/academies/presentation/pages/player_academy_dashboard_page.dart';
import '../../../features/auth/presentation/pages/login_page.dart';
import '../../../features/coaches/presentation/pages/coach_management_dashboard_page.dart';
import '../../../features/marketplace/presentation/pages/seller_dashboard_page.dart'
    as marketplace_seller;
import '../../../features/marketplace/presentation/pages/seller_inventory_page.dart';
import '../../../features/marketplace/presentation/pages/seller_orders_page.dart';
import '../../../features/marketplace/presentation/pages/seller_products_page.dart';
import '../../../features/organizer/presentation/pages/create_event_stepper_page.dart';
import '../../../features/organizer/presentation/pages/organizer_dashboard_page.dart';
import '../../../features/organizer/presentation/pages/organizer_forgot_password_page.dart';
import '../../../features/organizer/presentation/pages/organizer_signup_page.dart';
import '../../../features/organizer/presentation/pages/organizer_team_registrations_page.dart';
import '../../../features/partner_dashboards/academy/presentation/pages/academy_attendance_page.dart';
import '../../../features/partner_dashboards/academy/presentation/pages/academy_batches_page.dart';
import '../../../features/partner_dashboards/academy/presentation/pages/academy_players_page.dart';
import '../../../features/partner_dashboards/coach/presentation/pages/coach_availability_page.dart';
import '../../../features/partner_dashboards/coach/presentation/pages/coach_dashboard_page.dart';
import '../../../features/partner_dashboards/coach/presentation/pages/coach_earnings_page.dart';
import '../../../features/partner_dashboards/coach/presentation/pages/coach_notes_page.dart';
import '../../../features/partner_dashboards/presentation/pages/ground_and_academies_dashboard_page.dart';
import '../../../features/partner_dashboards/presentation/pages/workspace_selection_page.dart';

final List<RouteBase> partnerRoutes = [
  GoRoute(
    path: AppRoutes.workspaceSelection,
    builder: (context, state) => const WorkspaceSelectionPage(),
  ),
  GoRoute(
    path: AppRoutes.academyDashboard,
    builder: (context, state) => const GroundAndAcademiesDashboardPage(),
  ),
  GoRoute(
    path: AppRoutes.academyPlayers,
    builder: (context, state) => const AcademyPlayersPage(),
  ),
  GoRoute(
    path: AppRoutes.academyBatches,
    builder: (context, state) => const AcademyBatchesPage(),
  ),
  GoRoute(
    path: AppRoutes.academyAttendance,
    builder: (context, state) => const AcademyAttendancePage(),
  ),
  GoRoute(
    path: AppRoutes.coachDashboard,
    builder: (context, state) => const CoachDashboardPage(),
  ),
  GoRoute(
    path: AppRoutes.coachAvailability,
    builder: (context, state) => const CoachAvailabilityPage(),
  ),
  GoRoute(
    path: AppRoutes.coachNotes,
    builder: (context, state) => const CoachNotesPage(),
  ),
  GoRoute(
    path: AppRoutes.coachEarnings,
    builder: (context, state) => const CoachEarningsPage(),
  ),
  GoRoute(
    path: AppRoutes.organizerSignup,
    builder: (context, state) => const OrganizerSignupPage(),
  ),
  GoRoute(
    path: AppRoutes.organizerLogin,
    builder: (context, state) => const LoginPage(),
  ),
  GoRoute(
    path: AppRoutes.organizerForgotPassword,
    builder: (context, state) => const OrganizerForgotPasswordPage(),
  ),
  GoRoute(
    path: AppRoutes.organizerDashboard,
    builder: (context, state) =>
        const OrganizerDashboardPage(activeTab: 'dashboard'),
  ),
  GoRoute(
    path: AppRoutes.organizerGroundsAcademies,
    builder: (context, state) =>
        const OrganizerDashboardPage(activeTab: 'grounds_academies'),
  ),
  GoRoute(
    path: AppRoutes.organizerEvents,
    builder: (context, state) =>
        const OrganizerDashboardPage(activeTab: 'events'),
  ),
  GoRoute(
    path: AppRoutes.organizerEventsCreate,
    builder: (context, state) => const CreateEventStepperPage(),
  ),
  GoRoute(
    path: AppRoutes.organizerTeams,
    builder: (context, state) =>
        const OrganizerDashboardPage(activeTab: 'teams'),
  ),
  GoRoute(
    path: AppRoutes.organizerPlayers,
    builder: (context, state) =>
        const OrganizerDashboardPage(activeTab: 'players'),
  ),
  GoRoute(
    path: AppRoutes.organizerMatches,
    builder: (context, state) =>
        const OrganizerDashboardPage(activeTab: 'matches'),
  ),
  GoRoute(
    path: AppRoutes.organizerRules,
    builder: (context, state) =>
        const OrganizerDashboardPage(activeTab: 'rules'),
  ),
  GoRoute(
    path: AppRoutes.organizerSettings,
    builder: (context, state) =>
        const OrganizerDashboardPage(activeTab: 'settings'),
  ),
  GoRoute(
    path: AppRoutes.organizerRegistrations,
    builder: (context, state) => const OrganizerTeamRegistrationsPage(),
  ),
  GoRoute(
    path: AppRoutes.academyAdminDashboard,
    builder: (context, state) => const AcademyAdminDashboardPage(),
  ),
  GoRoute(
    path: AppRoutes.playerAcademyDashboard,
    builder: (context, state) => const PlayerAcademyDashboardPage(),
  ),
  GoRoute(
    path: AppRoutes.coachManagementDashboard,
    builder: (context, state) => const CoachManagementDashboardPage(),
  ),
  GoRoute(
    path: AppRoutes.sellerDashboard,
    builder: (context, state) {
      final extra = state.extra;
      final sellerId = (extra is String && extra.isNotEmpty)
          ? extra
          : (ProviderScope.containerOf(context, listen: false)
                  .read(currentUserProvider)
                  ?.id ??
              '');
      return marketplace_seller.SellerDashboardPage(sellerId: sellerId);
    },
  ),
  GoRoute(
    path: AppRoutes.sellerProducts,
    builder: (context, state) {
      final extra = state.extra;
      final sellerId = (extra is String && extra.isNotEmpty)
          ? extra
          : (ProviderScope.containerOf(context, listen: false)
                  .read(currentUserProvider)
                  ?.id ??
              '');
      return SellerProductsPage(sellerId: sellerId);
    },
  ),
  GoRoute(
    path: AppRoutes.sellerInventory,
    builder: (context, state) {
      final extra = state.extra;
      final sellerId = (extra is String && extra.isNotEmpty)
          ? extra
          : (ProviderScope.containerOf(context, listen: false)
                  .read(currentUserProvider)
                  ?.id ??
              '');
      return SellerInventoryPage(sellerId: sellerId);
    },
  ),
  GoRoute(
    path: AppRoutes.sellerOrders,
    builder: (context, state) {
      final extra = state.extra;
      final sellerId = (extra is String && extra.isNotEmpty)
          ? extra
          : (ProviderScope.containerOf(context, listen: false)
                  .read(currentUserProvider)
                  ?.id ??
              '');
      return SellerOrdersPage(sellerId: sellerId);
    },
  ),
];
