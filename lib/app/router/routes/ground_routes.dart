import 'package:go_router/go_router.dart';
import '../app_routes.dart';
import '../../../features/grounds/domain/entities/ground_booking.dart';
import '../../../features/grounds/domain/entities/ground_enums.dart';
import '../../../features/grounds/domain/entities/sports_venue.dart';
import '../../../features/grounds/presentation/pages/add_edit_ground_page.dart';
import '../../../features/grounds/presentation/pages/ground_book_page.dart';
import '../../../features/grounds/presentation/pages/ground_booking_confirmation_page.dart';
import '../../../features/grounds/presentation/pages/ground_booking_detail_page.dart';
import '../../../features/grounds/presentation/pages/ground_booking_summary_page.dart';
import '../../../features/grounds/presentation/pages/ground_detail_page.dart';
import '../../../features/grounds/presentation/pages/my_ground_bookings_page.dart';
import '../../../features/grounds/presentation/pages/venue_map_page.dart';
import '../../../features/partner_dashboards/presentation/pages/ground_and_academies_dashboard_page.dart';
import '../../../features/sports_places/domain/entities/sports_place.dart';
import '../../../features/sports_places/presentation/pages/google_nearby_sports_page.dart';
import '../../../features/sports_places/presentation/pages/map_discovery_page.dart';
import '../../../features/sports_places/presentation/pages/place_detail_placeholder_page.dart';

final List<RouteBase> groundRoutes = [
  GoRoute(
    path: AppRoutes.discoverMap,
    builder: (context, state) => const MapDiscoveryPage(),
  ),
  GoRoute(
    path: AppRoutes.placeDetail,
    builder: (context, state) {
      final id = state.pathParameters['id'] ?? 'unknown';
      final place = state.extra is SportsPlace ? state.extra as SportsPlace : null;
      return PlaceDetailPage(placeId: id, place: place);
    },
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
            qrCodeData: 'GRD-948102|||current_user',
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
      return GroundBookingDetailPage(bookingId: id, initialBooking: booking);
    },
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
];
