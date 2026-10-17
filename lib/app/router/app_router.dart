import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/providers/core_providers.dart';
import '../../core/utils/navigation_utils.dart';
import '../../core/widgets/app_shell.dart';
import '../../features/home/presentation/pages/discover_page.dart';
import '../../features/academies/presentation/pages/academies_page.dart';
import '../../features/academies/presentation/pages/academy_detail_page.dart';
import '../../features/academies/presentation/pages/book_session_page.dart';
import '../../features/academies/presentation/pages/join_academy_page.dart';
import '../../features/academies/presentation/pages/my_academies_page.dart';
import '../../features/academies/presentation/pages/my_bookings_page.dart';
import '../../features/sports_places/presentation/pages/google_nearby_sports_page.dart';
import '../../features/ai_assistant/presentation/pages/ai_assistant_page.dart';
import '../../features/ai_assistant/presentation/pages/ai_conversation_history_page.dart';
import '../../features/ai_assistant/presentation/pages/ai_voice_page.dart';
import '../../features/auth/domain/entities/user_role.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/sign_up_page.dart';
import '../../features/auth/presentation/pages/otp_verification_page.dart';
import '../../features/auth/presentation/pages/role_selection_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/auth/presentation/providers/auth_notifier.dart';
import '../../features/auth/presentation/providers/auth_state.dart';
import '../../features/admin/presentation/pages/admin_analytics_page.dart';
import '../../features/tournaments/presentation/pages/create_tournament_page.dart';
import '../../features/tournaments/presentation/pages/live_match_scoring_page.dart';
import '../../features/tournaments/presentation/pages/official_assignment_page.dart';
import '../../features/tournaments/presentation/pages/tournament_leaderboard_page.dart';
import '../../features/tournaments/presentation/pages/player_statistics_page.dart';
import '../../features/tournaments/presentation/pages/reschedule_approval_page.dart';
import '../../features/tournaments/presentation/pages/my_tournaments_page.dart';
import '../../features/tournaments/presentation/pages/team_registration_page.dart';
import '../../features/notifications/presentation/pages/notifications_page.dart';
import '../../features/notifications/presentation/pages/notification_detail_page.dart';
import '../../features/notifications/presentation/pages/notification_settings_page.dart';
import '../../features/notifications/presentation/pages/match_alert_settings_page.dart';
import '../../features/notifications/presentation/pages/tournament_alert_settings_page.dart';
import '../../features/notifications/presentation/pages/academy_alert_settings_page.dart';
import '../../features/notifications/presentation/pages/booking_alert_settings_page.dart';
import '../../features/notifications/presentation/pages/marketplace_alert_settings_page.dart';
import '../../features/sports_profile/presentation/pages/public_player_profile_page.dart';
import '../../features/sports_profile/presentation/pages/sports_onboarding_page.dart';
import '../../features/sports_profile/presentation/pages/sports_profile_page.dart';
import '../../features/admin/presentation/pages/admin_dashboard_page.dart';
import '../../features/admin/presentation/pages/admin_marketplace_page.dart';
import '../../features/admin/presentation/pages/admin_users_page.dart';
import '../../features/admin/presentation/pages/audit_logs_page.dart';
import '../../features/admin/presentation/pages/report_center_page.dart';
import '../../features/admin/presentation/pages/verification_center_page.dart';
import '../../features/partner_dashboards/academy/presentation/pages/academy_attendance_page.dart';
import '../../features/partner_dashboards/academy/presentation/pages/academy_batches_page.dart';
import '../../features/partner_dashboards/academy/presentation/pages/academy_players_page.dart';
import '../../features/partner_dashboards/coach/presentation/pages/coach_availability_page.dart';
import '../../features/partner_dashboards/coach/presentation/pages/coach_dashboard_page.dart';
import '../../features/partner_dashboards/coach/presentation/pages/coach_earnings_page.dart';
import '../../features/organizer/presentation/pages/organizer_signup_page.dart';
import '../../features/organizer/presentation/pages/organizer_forgot_password_page.dart';
import '../../features/organizer/presentation/pages/organizer_dashboard_page.dart';
import '../../features/organizer/presentation/pages/organizer_team_registrations_page.dart';
import '../../features/organizer/presentation/pages/create_event_stepper_page.dart';
import '../../features/partner_dashboards/coach/presentation/pages/coach_notes_page.dart';
import '../../features/grounds/presentation/pages/venue_map_page.dart';
import '../../features/tournaments/presentation/pages/organizer_tournament_dashboard_page.dart';
import '../../features/tournaments/presentation/pages/player_tournament_dashboard_page.dart';
import '../../features/partner_dashboards/presentation/pages/workspace_selection_page.dart';
import '../../features/partner_dashboards/presentation/pages/ground_and_academies_dashboard_page.dart';
import '../../features/player_performance/presentation/pages/player_goals_page.dart';
import '../../features/player_performance/presentation/pages/player_performance_dashboard_page.dart';
import '../../features/player_performance/presentation/pages/player_performance_report_page.dart';
import '../../features/player_performance/presentation/pages/player_records_page.dart';
import '../../features/player_performance/presentation/pages/training_history_page.dart';
import '../../features/payments/presentation/pages/checkout_page.dart'
    as central_checkout;
import '../../features/payments/presentation/pages/invoice_detail_page.dart';
import '../../features/academies/presentation/pages/academy_announcements_page.dart';
import '../../features/academies/presentation/pages/academy_batches_page.dart'
    as academy_batches_detail;
import '../../features/academies/presentation/pages/academy_facilities_page.dart';
import '../../features/academies/presentation/pages/academy_facility_booking_page.dart';
import '../../features/academies/presentation/pages/academy_sports_page.dart';
import '../../features/academies/presentation/pages/membership_plans_page.dart';
import '../../features/academies/presentation/pages/membership_renewal_page.dart';
import '../../features/academies/presentation/pages/membership_success_page.dart';
import '../../features/academies/presentation/pages/my_attendance_page.dart';
import '../../features/academies/presentation/pages/my_membership_page.dart';
import '../../features/academies/presentation/pages/training_sessions_page.dart';
import '../../features/coaches/presentation/pages/book_coach_page.dart';
import '../../features/coaches/presentation/pages/coach_profile_page.dart';
import '../../features/payments/presentation/pages/partner_earnings_page.dart';
import '../../features/payments/presentation/pages/payment_history_page.dart'
    as central_payments;
import '../../features/payments/presentation/pages/subscription_plans_page.dart';
import '../../features/payments/presentation/pages/wallet_page.dart';
import '../../features/academies/presentation/pages/academy_admin_dashboard_page.dart';
import '../../features/academies/presentation/pages/player_academy_dashboard_page.dart';
import '../../features/coaches/presentation/pages/coach_management_dashboard_page.dart';
import '../../features/coaches/domain/entities/coach_booking.dart';
import '../../features/coaches/domain/entities/coach_enums.dart';
import '../../features/coaches/presentation/pages/coach_book_page.dart';
import '../../features/coaches/presentation/pages/coach_booking_confirmation_page.dart';
import '../../features/coaches/presentation/pages/coach_booking_detail_page.dart';
import '../../features/coaches/presentation/pages/coach_booking_summary_page.dart';
import '../../features/coaches/presentation/pages/coach_detail_page.dart';
import '../../features/coaches/presentation/pages/coaches_page.dart';
import '../../features/coaches/presentation/pages/my_coach_bookings_page.dart';
import '../../features/grounds/domain/entities/ground_booking.dart';
import '../../features/grounds/domain/entities/ground_enums.dart';
import '../../features/grounds/presentation/pages/ground_book_page.dart';
import '../../features/grounds/presentation/pages/ground_booking_confirmation_page.dart';
import '../../features/grounds/presentation/pages/ground_booking_detail_page.dart';
import '../../features/grounds/presentation/pages/ground_booking_summary_page.dart';
import '../../features/grounds/presentation/pages/ground_detail_page.dart';
import '../../features/grounds/presentation/pages/grounds_page.dart';
import '../../features/grounds/presentation/pages/my_ground_bookings_page.dart';
import '../../features/grounds/presentation/pages/add_edit_ground_page.dart';
import '../../features/grounds/domain/entities/sports_venue.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/marketplace/presentation/pages/cart_page.dart';
import '../../features/marketplace/presentation/pages/marketplace_page.dart';
import '../../features/marketplace/presentation/pages/order_confirmation_page.dart';
import '../../features/marketplace/presentation/pages/order_detail_page.dart';
import '../../features/marketplace/presentation/pages/orders_history_page.dart';
import '../../features/marketplace/presentation/pages/product_comparison_page.dart';
import '../../features/marketplace/presentation/pages/product_detail_page.dart';
import '../../features/marketplace/presentation/pages/product_list_page.dart';
import '../../features/marketplace/presentation/pages/return_request_page.dart';
import '../../features/marketplace/presentation/pages/seller_dashboard_page.dart'
    as marketplace_seller;
import '../../features/marketplace/presentation/pages/seller_detail_page.dart';
import '../../features/marketplace/presentation/pages/seller_inventory_page.dart';
import '../../features/marketplace/presentation/pages/seller_orders_page.dart';
import '../../features/marketplace/presentation/pages/seller_products_page.dart';
import '../../features/marketplace/presentation/pages/shipment_tracking_page.dart';
import '../../features/marketplace/presentation/pages/wishlist_page.dart';

import '../../features/matches/presentation/pages/match_detail_page.dart';
import '../../features/matches/presentation/pages/matches_page.dart';
import '../../features/notifications/presentation/pages/permission_explanation_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';

import '../../features/sports/presentation/pages/sport_discovery_page.dart';
import '../../features/sports_feed/presentation/pages/followed_entities_page.dart';
import '../../features/sports_feed/presentation/pages/sports_feed_page.dart';
import '../../features/sports_feed/presentation/pages/sports_news_page.dart';
import '../../features/sports_places/presentation/pages/map_discovery_page.dart';
import '../../features/sports_places/presentation/pages/place_detail_placeholder_page.dart';
import '../../features/tournaments/presentation/pages/team_detail_page.dart';
import '../../features/tournaments/presentation/pages/tournament_detail_page.dart';
import '../../features/tournaments/presentation/pages/tournament_fixtures_page.dart';
import '../../features/tournaments/presentation/pages/tournament_registration_confirmation_page.dart';
import '../../features/tournaments/presentation/pages/tournament_registration_page.dart';
import '../../features/tournaments/presentation/pages/tournament_registration_summary_page.dart';
import '../../features/tournaments/presentation/pages/tournament_standings_page.dart';
import '../../features/tournaments/presentation/pages/tournament_teams_page.dart';
import '../../features/tournaments/presentation/pages/tournaments_page.dart';
import '../../features/video_analysis/presentation/pages/coach_feedback_page.dart';
import '../../features/video_analysis/presentation/pages/my_videos_page.dart';
import '../../features/video_analysis/presentation/pages/performance_dashboard_page.dart';
import '../../features/video_analysis/presentation/pages/performance_history_page.dart';
import '../../features/video_analysis/presentation/pages/progress_comparison_page.dart';
import '../../features/video_analysis/presentation/pages/select_sport_analysis_page.dart';
import '../../features/video_analysis/presentation/pages/share_with_coach_page.dart';
import '../../features/video_analysis/presentation/pages/video_analysis_history_page.dart';
import '../../features/video_analysis/presentation/pages/video_analysis_home_page.dart';
import '../../features/video_analysis/presentation/pages/video_analysis_report_page.dart';
import '../../features/video_analysis/presentation/pages/video_analysis_result_page.dart';
import '../../features/video_analysis/presentation/pages/video_privacy_page.dart';
import '../../features/video_analysis/presentation/pages/video_record_page.dart';
import '../../features/video_analysis/presentation/pages/video_upload_page.dart';
import '../../features/video_analysis/presentation/pages/video_processing_page.dart';
import '../../features/video_analysis/presentation/pages/video_upload_preview_page.dart';
import '../../features/policies/presentation/pages/policy_center_page.dart';
import '../../features/policies/presentation/pages/policy_detail_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/admin/presentation/pages/admin_refund_review_page.dart';
import 'app_routes.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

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
          return loc == AppRoutes.roleSelection ? null : AppRoutes.roleSelection;

        case Authenticated(activeRole: final role):
          if (isAuthFlow) {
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
                  'Location "${state.uri}" does not exist.',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                  textAlign: TextAlign.center,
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
      // Root Path Redirect
      GoRoute(
        path: '/',
        redirect: (context, state) => AppRoutes.home,
      ),
      // Auth Flow Pages
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) {
          final stepStr = state.uri.queryParameters['step'];
          final initial =
              stepStr != null ? (int.tryParse(stepStr) ?? 1) - 1 : 0;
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

      // App Shell with Persistent Navigation
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.sports,
                builder: (context, state) => const DiscoverPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.grounds,
                builder: (context, state) => const GroundsPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.matches,
                builder: (context, state) => const MatchesPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.player,
                builder: (context, state) => const SportsProfilePage(),
              ),
            ],
          ),
        ],
      ),

      // Map & Discovery Routes
      GoRoute(
        path: AppRoutes.discoverMap,
        builder: (context, state) => const MapDiscoveryPage(),
      ),
      GoRoute(
        path: AppRoutes.placeDetail,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'unknown';
          return PlaceDetailPlaceholderPage(placeId: id);
        },
      ),

      // Sport Discovery Detail Route
      GoRoute(
        path: '/sports/:sportId',
        builder: (context, state) {
          final sportId = state.pathParameters['sportId'] ?? 'cricket';
          return SportDiscoveryPage(sportId: sportId);
        },
      ),

      // Feature Detail Routes
      GoRoute(
        path: AppRoutes.academies,
        builder: (context, state) => const AcademiesPage(),
      ),
      GoRoute(
        path: AppRoutes.academyDetail,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'unknown';
          return AcademyDetailPage(academyId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.academyJoin,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'unknown';
          return JoinAcademyPage(
            academyId: id,
            extraData: state.extra as Map<String, dynamic>?,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.academyBookSession,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'unknown';
          return BookSessionPage(academyId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.myAcademies,
        builder: (context, state) => const MyAcademiesPage(),
      ),
      GoRoute(
        path: AppRoutes.bookings,
        builder: (context, state) => const MyBookingsPage(),
      ),
      GoRoute(
        path: AppRoutes.googleNearbySports,
        builder: (context, state) => const GoogleNearbySportsPage(),
      ),
      GoRoute(
        path: AppRoutes.groundDetail,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'unknown';
          return GroundDetailPage(groundId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.groundBook,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'unknown';
          return GroundBookPage(groundId: id);
        },
      ),
      GoRoute(
        path: '/grounds/:id/book',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'unknown';
          return GroundBookPage(groundId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.groundBookSummary,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'unknown';
          return GroundBookingSummaryPage(groundId: id);
        },
      ),
      GoRoute(
        path: '/grounds/:id/book/summary',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'unknown';
          return GroundBookingSummaryPage(groundId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.groundBookConfirmation,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'unknown';
          final booking = state.extra as GroundBooking?;
          if (booking == null) {
            return GroundBookingConfirmationPage(
              booking: GroundBooking(
                id: 'gb_conf',
                bookingNumber: 'GRD-PENDING',
                userId: 'user',
                venueId: id,
                venueName: 'Sports Arena',
                resourceId: 'res_1_1',
                resourceName: 'Badminton Court 1',
                sportId: 'badminton',
                sportName: 'BADMINTON',
                date: '2026-08-26',
                startTime: '06:00 PM',
                endTime: '07:00 PM',
                status: GroundBookingStatus.confirmed,
                paymentId: 'PAY-ORD-9912',
                amountInPaise: 40000,
                platformFeeInPaise: 800,
                taxInPaise: 7344,
                totalAmountInPaise: 48144,
                currency: 'INR',
                selectedEquipments: [],
                qrCodeData: 'GRD-948102|venue_1|res_1_1|current_user',
                createdAt: DateTime.now(),
              ),
            );
          }
          return GroundBookingConfirmationPage(booking: booking);
        },
      ),
      GoRoute(
        path: AppRoutes.myGroundBookings,
        builder: (context, state) => const MyGroundBookingsPage(),
      ),
      GoRoute(
        path: AppRoutes.groundBookingDetail,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'unknown';
          final booking = state.extra as GroundBooking?;
          return GroundBookingDetailPage(
              bookingId: id, initialBooking: booking);
        },
      ),
      GoRoute(
        path: AppRoutes.coaches,
        builder: (context, state) => const CoachesPage(),
      ),
      GoRoute(
        path: AppRoutes.coachDetail,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'unknown';
          return CoachDetailPage(coachId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.coachBook,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'unknown';
          return CoachBookPage(coachId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.coachBookSummary,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return CoachBookingSummaryPage(bookingData: extra);
        },
      ),
      GoRoute(
        path: AppRoutes.coachBookConfirmation,
        builder: (context, state) {
          final booking = state.extra as CoachBooking?;
          if (booking == null) {
            final fallback = CoachBooking(
              id: 'c_bk_conf',
              bookingNumber: 'COACH-PENDING',
              userId: 'user',
              coachId: 'coach_1',
              coachName: 'Coach',
              pricingPlanId: 'plan_1_1',
              coachingType: CoachingType.oneToOne,
              sportId: 'cricket',
              sportName: 'CRICKET',
              date: '2026-08-26',
              startTime: '06:00 AM',
              endTime: '07:00 AM',
              status: CoachBookingStatus.confirmed,
              paymentId: 'PAY-ORD-4412',
              amountInPaise: 80000,
              platformFeeInPaise: 1600,
              taxInPaise: 14688,
              totalAmountInPaise: 96288,
              currency: 'INR',
              qrCodeData: 'COACH-982104|coach_1|current_user',
              createdAt: DateTime.now(),
            );
            return CoachBookingConfirmationPage(booking: fallback);
          }
          return CoachBookingConfirmationPage(booking: booking);
        },
      ),
      GoRoute(
        path: AppRoutes.myCoachBookings,
        builder: (context, state) => const MyCoachBookingsPage(),
      ),
      GoRoute(
        path: AppRoutes.coachBookingDetail,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'unknown';
          return CoachBookingDetailPage(bookingId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.createTournamentDetail,
        builder: (context, state) => const CreateTournamentPage(),
      ),
      GoRoute(
        path: AppRoutes.liveScoring,
        builder: (context, state) {
          var id = state.pathParameters['id'];
          if (id == null || id == ':id' || id.isEmpty) {
            id = 'da81ae1b-9850-482e-9f31-c4052d2a6079';
          }
          return LiveMatchScoringPage(matchId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.officialAssignment,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'match_101';
          return OfficialAssignmentPage(matchId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.tournamentLeaderboard,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'tourn_1';
          return TournamentLeaderboardPage(tournamentId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.playerStats,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'tourn_1';
          return PlayerStatisticsPage(tournamentId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.rescheduleApproval,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'tourn_1';
          return RescheduleApprovalPage(tournamentId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.myTournaments,
        builder: (context, state) => const MyTournamentsPage(),
      ),
      GoRoute(
        path: AppRoutes.teamRegistration,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'tourn_1';
          return TeamRegistrationPage(tournamentId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.notifications,
        builder: (context, state) => const NotificationsPage(),
      ),
      GoRoute(
        path: AppRoutes.notificationDetail,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'notif_101';
          return NotificationDetailPage(notificationId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.notificationSettings,
        builder: (context, state) => const NotificationSettingsPage(),
      ),
      GoRoute(
        path: AppRoutes.matchAlertSettings,
        builder: (context, state) => const MatchAlertSettingsPage(),
      ),
      GoRoute(
        path: AppRoutes.tournamentAlertSettings,
        builder: (context, state) => const TournamentAlertSettingsPage(),
      ),
      GoRoute(
        path: AppRoutes.academyAlertSettings,
        builder: (context, state) => const AcademyAlertSettingsPage(),
      ),
      GoRoute(
        path: AppRoutes.bookingAlertSettings,
        builder: (context, state) => const BookingAlertSettingsPage(),
      ),
      GoRoute(
        path: AppRoutes.marketplaceAlertSettings,
        builder: (context, state) => const MarketplaceAlertSettingsPage(),
      ),
      GoRoute(
        path: AppRoutes.tournaments,
        builder: (context, state) => const TournamentsPage(),
      ),
      GoRoute(
        path: AppRoutes.matchDetail,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'unknown';
          return MatchDetailPage(matchId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.tournamentDetail,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'unknown';
          return TournamentDetailPage(tournamentId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.tournamentFixtures,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'unknown';
          return TournamentFixturesPage(tournamentId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.tournamentStandings,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'unknown';
          return TournamentStandingsPage(tournamentId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.tournamentTeams,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'unknown';
          return TournamentTeamsPage(tournamentId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.tournamentRegister,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'unknown';
          return TournamentRegistrationPage(tournamentId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.tournamentRegisterSummary,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'unknown';
          final teamId = state.uri.queryParameters['teamId'];
          final type = state.uri.queryParameters['type'];
          return TournamentRegistrationSummaryPage(
            tournamentId: id,
            teamId: teamId,
            type: type,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.tournamentRegisterConfirmation,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'unknown';
          final regId = state.uri.queryParameters['regId'] ?? 'REG-000';
          return TournamentRegistrationConfirmationPage(
            tournamentId: id,
            regId: regId,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.teamDetail,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'unknown';
          return TeamDetailPage(teamId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.ai,
        builder: (context, state) => const AiAssistantPage(),
      ),
      GoRoute(
        path: AppRoutes.aiHistory,
        builder: (context, state) => const AiConversationHistoryPage(),
      ),
      GoRoute(
        path: AppRoutes.videoAnalysis,
        builder: (context, state) => const VideoAnalysisHomePage(),
      ),
      GoRoute(
        path: AppRoutes.videoAnalysisUpload,
        builder: (context, state) => const VideoUploadPreviewPage(),
      ),
      GoRoute(
        path: AppRoutes.videoAnalysisSelectSport,
        builder: (context, state) {
          final sportId = state.extra as String?;
          return SelectSportAnalysisPage(initialSportId: sportId);
        },
      ),
      GoRoute(
        path: AppRoutes.videoAnalysisProcessing,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return VideoProcessingPage(sessionId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.videoAnalysisReport,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return VideoAnalysisReportPage(sessionId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.videoAnalysisHistory,
        builder: (context, state) => const VideoAnalysisHistoryPage(),
      ),
      GoRoute(
        path: AppRoutes.videoAnalysisProgress,
        builder: (context, state) => const ProgressComparisonPage(),
      ),
      GoRoute(
        path: AppRoutes.marketplace,
        builder: (context, state) => const MarketplacePage(),
      ),
      GoRoute(
        path: AppRoutes.marketplaceProducts,
        builder: (context, state) => const ProductListPage(),
      ),
      GoRoute(
        path: AppRoutes.productDetail,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return ProductDetailPage(productId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.cart,
        builder: (context, state) => const CartPage(),
      ),
      GoRoute(
        path: AppRoutes.wishlist,
        builder: (context, state) => const WishlistPage(),
      ),
      GoRoute(
        path: AppRoutes.orderConfirmation,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return OrderConfirmationPage(orderId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.orders,
        builder: (context, state) => const OrdersHistoryPage(),
      ),
      GoRoute(
        path: AppRoutes.orderDetail,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return OrderDetailPage(orderId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.sellerDetail,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return SellerDetailPage(sellerId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.permissionExplanation,
        builder: (context, state) => const PermissionExplanationPage(),
      ),
      GoRoute(
        path: AppRoutes.sportsFeed,
        builder: (context, state) => const SportsFeedPage(),
      ),
      GoRoute(
        path: AppRoutes.sportsNews,
        builder: (context, state) => const SportsNewsPage(),
      ),
      GoRoute(
        path: AppRoutes.followedEntities,
        builder: (context, state) => const FollowedEntitiesPage(),
      ),
      GoRoute(
        path: AppRoutes.admin,
        builder: (context, state) => const AdminDashboardPage(),
      ),
      GoRoute(
        path: AppRoutes.adminUsers,
        builder: (context, state) => const AdminUsersPage(),
      ),
      GoRoute(
        path: AppRoutes.adminVerification,
        builder: (context, state) => const VerificationCenterPage(),
      ),
      GoRoute(
        path: AppRoutes.adminReports,
        builder: (context, state) => const ReportCenterPage(),
      ),
      GoRoute(
        path: AppRoutes.adminAuditLogs,
        builder: (context, state) => const AuditLogsPage(),
      ),
      GoRoute(
        path: AppRoutes.adminAnalytics,
        builder: (context, state) => const AdminAnalyticsPage(),
      ),
      GoRoute(
        path: AppRoutes.adminMarketplace,
        builder: (context, state) => const AdminMarketplacePage(),
      ),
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
        builder: (context, state) => const OrganizerDashboardPage(activeTab: 'dashboard'),
      ),
      GoRoute(
        path: AppRoutes.organizerGroundsAcademies,
        builder: (context, state) => const OrganizerDashboardPage(activeTab: 'grounds_academies'),
      ),
      GoRoute(
        path: AppRoutes.organizerEvents,
        builder: (context, state) => const OrganizerDashboardPage(activeTab: 'events'),
      ),
      GoRoute(
        path: AppRoutes.organizerEventsCreate,
        builder: (context, state) => const CreateEventStepperPage(),
      ),
      GoRoute(
        path: AppRoutes.organizerTeams,
        builder: (context, state) => const OrganizerDashboardPage(activeTab: 'teams'),
      ),
      GoRoute(
        path: AppRoutes.organizerPlayers,
        builder: (context, state) => const OrganizerDashboardPage(activeTab: 'players'),
      ),
      GoRoute(
        path: AppRoutes.organizerMatches,
        builder: (context, state) => const OrganizerDashboardPage(activeTab: 'matches'),
      ),
      GoRoute(
        path: AppRoutes.organizerRules,
        builder: (context, state) => const OrganizerDashboardPage(activeTab: 'rules'),
      ),
      GoRoute(
        path: AppRoutes.organizerSettings,
        builder: (context, state) => const OrganizerDashboardPage(activeTab: 'settings'),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsPage(),
      ),
      GoRoute(
        path: AppRoutes.policies,
        builder: (context, state) => const PolicyCenterPage(),
      ),
      GoRoute(
        path: AppRoutes.policyDetail,
        builder: (context, state) {
          final type = state.pathParameters['type'] ?? 'TERMS_AND_CONDITIONS';
          return PolicyDetailPage(policyType: type);
        },
      ),
      GoRoute(
        path: AppRoutes.adminRefunds,
        builder: (context, state) => const AdminRefundReviewPage(),
      ),
      GoRoute(
        path: AppRoutes.playerPerformance,
        builder: (context, state) => const PlayerPerformanceDashboardPage(),
      ),
      GoRoute(
        path: AppRoutes.playerTraining,
        builder: (context, state) => const TrainingHistoryPage(),
      ),
      GoRoute(
        path: AppRoutes.playerGoals,
        builder: (context, state) => const PlayerGoalsPage(),
      ),
      GoRoute(
        path: AppRoutes.playerRecords,
        builder: (context, state) => const PlayerRecordsPage(),
      ),
      GoRoute(
        path: AppRoutes.playerReport,
        builder: (context, state) => const PlayerPerformanceReportPage(),
      ),
      GoRoute(
        path: AppRoutes.payments,
        builder: (context, state) =>
            const central_payments.PaymentHistoryPage(),
      ),
      GoRoute(
        path: AppRoutes.checkout,
        builder: (context, state) {
          final purpose =
              state.uri.queryParameters['purpose'] ?? 'groundBooking';
          final refId = state.uri.queryParameters['referenceId'] ?? 'GRD-101';
          final baseAmt = double.tryParse(
                  state.uri.queryParameters['baseAmount'] ?? '800.0') ??
              800.0;
          return central_checkout.CheckoutPage(
            purpose: purpose,
            referenceId: refId,
            baseAmount: baseAmt,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.wallet,
        builder: (context, state) => const WalletPage(),
      ),
      GoRoute(
        path: AppRoutes.subscriptions,
        builder: (context, state) => const SubscriptionPlansPage(),
      ),
      GoRoute(
        path: AppRoutes.partnerEarnings,
        builder: (context, state) => const PartnerEarningsPage(),
      ),
      GoRoute(
        path: AppRoutes.invoiceDetail,
        builder: (context, state) => const InvoiceDetailPage(),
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
        path: AppRoutes.venueMap,
        builder: (context, state) => const VenueMapPage(),
      ),
      GoRoute(
        path: AppRoutes.venueOwnerDashboard,
        builder: (context, state) => const GroundAndAcademiesDashboardPage(),
      ),
      GoRoute(
        path: AppRoutes.groundOwnerDashboard,
        builder: (context, state) => const GroundAndAcademiesDashboardPage(),
      ),
      GoRoute(
        path: AppRoutes.groundAdd,
        builder: (context, state) => const AddEditGroundPage(),
      ),
      GoRoute(
        path: AppRoutes.groundEdit,
        builder: (context, state) =>
            AddEditGroundPage(initialVenue: state.extra as SportsVenue?),
      ),
      GoRoute(
        path: AppRoutes.playerTournamentDashboard,
        builder: (context, state) => const PlayerTournamentDashboardPage(),
      ),
      GoRoute(
        path: AppRoutes.organizerTournamentDashboard,
        builder: (context, state) => const OrganizerTournamentDashboardPage(),
      ),
      GoRoute(
        path: AppRoutes.organizerRegistrations,
        builder: (context, state) => const OrganizerTeamRegistrationsPage(),
      ),
      GoRoute(
        path: AppRoutes.aiVoice,
        builder: (context, state) => const AiVoicePage(),
      ),
      GoRoute(
        path: AppRoutes.productCompare,
        builder: (context, state) => const ProductComparisonPage(),
      ),
      GoRoute(
        path: AppRoutes.shipmentTracking,
        builder: (context, state) {
          final trackingNumber = state.extra as String? ?? 'TRK1001';
          return ShipmentTrackingPage(trackingNumber: trackingNumber);
        },
      ),
      GoRoute(
        path: AppRoutes.returnRequest,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return ReturnRequestPage(
            orderId: args['orderId'] as String? ?? '',
            orderItemId: args['orderItemId'] as String? ?? '',
            userId: args['userId'] as String? ?? '',
            itemPriceInPaise: args['itemPriceInPaise'] as int? ?? 0,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.sellerDashboard,
        builder: (context, state) {
          final sellerId = state.extra as String? ?? 'seller_1';
          return marketplace_seller.SellerDashboardPage(sellerId: sellerId);
        },
      ),
      GoRoute(
        path: AppRoutes.sellerProducts,
        builder: (context, state) {
          final sellerId = state.extra as String? ?? 'seller_1';
          return SellerProductsPage(sellerId: sellerId);
        },
      ),
      GoRoute(
        path: AppRoutes.sellerInventory,
        builder: (context, state) {
          final sellerId = state.extra as String? ?? 'seller_1';
          return SellerInventoryPage(sellerId: sellerId);
        },
      ),
      GoRoute(
        path: AppRoutes.sellerOrders,
        builder: (context, state) {
          final sellerId = state.extra as String? ?? 'seller_1';
          return SellerOrdersPage(sellerId: sellerId);
        },
      ),
      GoRoute(
        path: AppRoutes.performance,
        builder: (context, state) => const PerformanceDashboardPage(),
      ),
      GoRoute(
        path: AppRoutes.performanceHistory,
        builder: (context, state) => const PerformanceHistoryPage(),
      ),
      GoRoute(
        path: AppRoutes.videos,
        builder: (context, state) => const MyVideosPage(),
      ),
      GoRoute(
        path: AppRoutes.videoUpload,
        builder: (context, state) => const VideoUploadPage(),
      ),
      GoRoute(
        path: AppRoutes.videoRecord,
        builder: (context, state) => const VideoRecordPage(),
      ),
      GoRoute(
        path: AppRoutes.videoShare,
        builder: (context, state) {
          final videoId = state.pathParameters['id'] ?? 'vid_101';
          return ShareWithCoachPage(videoId: videoId);
        },
      ),
      GoRoute(
        path: AppRoutes.videoFeedback,
        builder: (context, state) {
          final videoId = state.pathParameters['id'] ?? 'vid_101';
          return CoachFeedbackPage(videoId: videoId);
        },
      ),
      GoRoute(
        path: AppRoutes.playerVideoAnalysisDetail,
        builder: (context, state) {
          final videoId = state.extra as String? ?? 'vid_101';
          return VideoAnalysisResultPage(videoId: videoId);
        },
      ),
      GoRoute(
        path: AppRoutes.videoPrivacy,
        builder: (context, state) {
          final videoId = state.pathParameters['id'] ?? 'vid_101';
          return VideoPrivacyPage(videoId: videoId);
        },
      ),
      GoRoute(
        path: AppRoutes.academySports,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'academy_101';
          return AcademySportsPage(academyId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.academyBatchesDetail,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'academy_101';
          return academy_batches_detail.AcademyBatchesPage(academyId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.academyPlans,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'academy_101';
          return MembershipPlansPage(academyId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.academyJoinDetail,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'academy_101';
          final planId = state.uri.queryParameters['planId'];
          return JoinAcademyPage(
            academyId: id,
            initialPlanId: planId,
            extraData: state.extra as Map<String, dynamic>?,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.membershipSuccess,
        builder: (context, state) {
          final id = state.uri.queryParameters['id'];
          return MembershipSuccessPage(membershipId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.myMemberships,
        builder: (context, state) => const MyMembershipPage(),
      ),
      GoRoute(
        path: AppRoutes.membershipRenewal,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'mem_101';
          return MembershipRenewalPage(membershipId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.academyFacilitiesDetail,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'academy_101';
          return AcademyFacilitiesPage(academyId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.facilityBook,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'af_1';
          return AcademyFacilityBookingPage(facilityId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.trainingSessionsDetail,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'academy_101';
          return TrainingSessionsPage(academyId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.myAttendance,
        builder: (context, state) => const MyAttendancePage(),
      ),
      GoRoute(
        path: AppRoutes.coachProfileDetail,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'coach_1';
          return CoachProfilePage(coachId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.bookCoachDetail,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'coach_1';
          return BookCoachPage(coachId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.academyAnnouncementsDetail,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'academy_101';
          return AcademyAnnouncementsPage(academyId: id);
        },
      ),
    ],
  );
});
