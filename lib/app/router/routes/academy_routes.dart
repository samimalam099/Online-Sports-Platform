import 'package:go_router/go_router.dart';
import '../app_routes.dart';
import '../../../features/academies/presentation/pages/academies_page.dart';
import '../../../features/academies/presentation/pages/academy_announcements_page.dart';
import '../../../features/academies/presentation/pages/academy_batches_page.dart'
    as academy_batches_detail;
import '../../../features/academies/presentation/pages/academy_detail_page.dart';
import '../../../features/academies/presentation/pages/academy_facilities_page.dart';
import '../../../features/academies/presentation/pages/academy_facility_booking_page.dart';
import '../../../features/academies/presentation/pages/academy_sports_page.dart';
import '../../../features/academies/presentation/pages/book_session_page.dart';
import '../../../features/academies/presentation/pages/join_academy_page.dart';
import '../../../features/academies/presentation/pages/membership_plans_page.dart';
import '../../../features/academies/presentation/pages/membership_renewal_page.dart';
import '../../../features/academies/presentation/pages/membership_success_page.dart';
import '../../../features/academies/presentation/pages/my_academies_page.dart';
import '../../../features/academies/presentation/pages/my_attendance_page.dart';
import '../../../features/academies/presentation/pages/my_bookings_page.dart';
import '../../../features/academies/presentation/pages/my_membership_page.dart';
import '../../../features/academies/presentation/pages/training_sessions_page.dart';
import '../../../features/coaches/domain/entities/coach_booking.dart';
import '../../../features/coaches/domain/entities/coach_enums.dart';
import '../../../features/coaches/presentation/pages/book_coach_page.dart';
import '../../../features/coaches/presentation/pages/coach_book_page.dart';
import '../../../features/coaches/presentation/pages/coach_booking_confirmation_page.dart';
import '../../../features/coaches/presentation/pages/coach_booking_detail_page.dart';
import '../../../features/coaches/presentation/pages/coach_booking_summary_page.dart';
import '../../../features/coaches/presentation/pages/coach_detail_page.dart';
import '../../../features/coaches/presentation/pages/coach_profile_page.dart';
import '../../../features/coaches/presentation/pages/coaches_page.dart';
import '../../../features/coaches/presentation/pages/my_coach_bookings_page.dart';

final List<RouteBase> academyRoutes = [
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
          coachId: '',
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
          qrCodeData: 'COACH-982104||current_user',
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
    path: AppRoutes.academySports,
    builder: (context, state) {
      final id = state.pathParameters['id'] ?? '';
      return AcademySportsPage(academyId: id);
    },
  ),
  GoRoute(
    path: AppRoutes.academyBatchesDetail,
    builder: (context, state) {
      final id = state.pathParameters['id'] ?? '';
      return academy_batches_detail.AcademyBatchesPage(academyId: id);
    },
  ),
  GoRoute(
    path: AppRoutes.academyPlans,
    builder: (context, state) {
      final id = state.pathParameters['id'] ?? '';
      return MembershipPlansPage(academyId: id);
    },
  ),
  GoRoute(
    path: AppRoutes.academyJoinDetail,
    builder: (context, state) {
      final id = state.pathParameters['id'] ?? '';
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
      final id = state.pathParameters['id'] ?? '';
      return MembershipRenewalPage(membershipId: id);
    },
  ),
  GoRoute(
    path: AppRoutes.academyFacilitiesDetail,
    builder: (context, state) {
      final id = state.pathParameters['id'] ?? '';
      return AcademyFacilitiesPage(academyId: id);
    },
  ),
  GoRoute(
    path: AppRoutes.facilityBook,
    builder: (context, state) {
      final id = state.pathParameters['id'] ?? '';
      return AcademyFacilityBookingPage(facilityId: id);
    },
  ),
  GoRoute(
    path: AppRoutes.trainingSessionsDetail,
    builder: (context, state) {
      final id = state.pathParameters['id'] ?? '';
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
      final id = state.pathParameters['id'] ?? '';
      return CoachProfilePage(coachId: id);
    },
  ),
  GoRoute(
    path: AppRoutes.bookCoachDetail,
    builder: (context, state) {
      final id = state.pathParameters['id'] ?? '';
      return BookCoachPage(coachId: id);
    },
  ),
  GoRoute(
    path: AppRoutes.academyAnnouncementsDetail,
    builder: (context, state) {
      final id = state.pathParameters['id'] ?? '';
      return AcademyAnnouncementsPage(academyId: id);
    },
  ),
];
