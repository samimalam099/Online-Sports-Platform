import 'package:go_router/go_router.dart';
import '../app_routes.dart';
import '../../../features/admin/presentation/pages/admin_analytics_page.dart';
import '../../../features/admin/presentation/pages/admin_dashboard_page.dart';
import '../../../features/admin/presentation/pages/admin_marketplace_page.dart';
import '../../../features/admin/presentation/pages/admin_refund_review_page.dart';
import '../../../features/admin/presentation/pages/admin_users_page.dart';
import '../../../features/admin/presentation/pages/audit_logs_page.dart';
import '../../../features/admin/presentation/pages/report_center_page.dart';
import '../../../features/admin/presentation/pages/verification_center_page.dart';
import '../../../features/ai_assistant/presentation/pages/ai_assistant_page.dart';
import '../../../features/ai_assistant/presentation/pages/ai_conversation_history_page.dart';
import '../../../features/ai_assistant/presentation/pages/ai_voice_page.dart';
import '../../../features/marketplace/presentation/pages/cart_page.dart';
import '../../../features/marketplace/presentation/pages/marketplace_page.dart';
import '../../../features/marketplace/presentation/pages/order_confirmation_page.dart';
import '../../../features/marketplace/presentation/pages/order_detail_page.dart';
import '../../../features/marketplace/presentation/pages/orders_history_page.dart';
import '../../../features/marketplace/presentation/pages/product_comparison_page.dart';
import '../../../features/marketplace/presentation/pages/product_detail_page.dart';
import '../../../features/marketplace/presentation/pages/product_list_page.dart';
import '../../../features/marketplace/presentation/pages/return_request_page.dart';
import '../../../features/marketplace/presentation/pages/seller_detail_page.dart';
import '../../../features/marketplace/presentation/pages/shipment_tracking_page.dart';
import '../../../features/marketplace/presentation/pages/wishlist_page.dart';
import '../../../features/notifications/presentation/pages/academy_alert_settings_page.dart';
import '../../../features/notifications/presentation/pages/booking_alert_settings_page.dart';
import '../../../features/notifications/presentation/pages/marketplace_alert_settings_page.dart';
import '../../../features/notifications/presentation/pages/match_alert_settings_page.dart';
import '../../../features/notifications/presentation/pages/notification_detail_page.dart';
import '../../../features/notifications/presentation/pages/notification_settings_page.dart';
import '../../../features/notifications/presentation/pages/notifications_page.dart';
import '../../../features/notifications/presentation/pages/tournament_alert_settings_page.dart';
import '../../../features/player_performance/presentation/pages/player_goals_page.dart';
import '../../../features/player_performance/presentation/pages/player_performance_dashboard_page.dart';
import '../../../features/player_performance/presentation/pages/player_performance_report_page.dart';
import '../../../features/player_performance/presentation/pages/player_records_page.dart';
import '../../../features/player_performance/presentation/pages/training_history_page.dart';
import '../../../features/policies/presentation/pages/policy_center_page.dart';
import '../../../features/policies/presentation/pages/policy_detail_page.dart';
import '../../../features/settings/presentation/pages/settings_page.dart';
import '../../../features/sports/presentation/pages/sport_discovery_page.dart';
import '../../../features/sports_feed/presentation/pages/followed_entities_page.dart';
import '../../../features/sports_feed/presentation/pages/sports_feed_page.dart';
import '../../../features/sports_feed/presentation/pages/sports_news_page.dart';
import '../../../features/video_analysis/presentation/pages/coach_feedback_page.dart';
import '../../../features/video_analysis/presentation/pages/my_videos_page.dart';
import '../../../features/video_analysis/presentation/pages/performance_dashboard_page.dart';
import '../../../features/video_analysis/presentation/pages/performance_history_page.dart';
import '../../../features/video_analysis/presentation/pages/progress_comparison_page.dart';
import '../../../features/video_analysis/presentation/pages/select_sport_analysis_page.dart';
import '../../../features/video_analysis/presentation/pages/share_with_coach_page.dart';
import '../../../features/video_analysis/presentation/pages/video_analysis_history_page.dart';
import '../../../features/video_analysis/presentation/pages/video_analysis_home_page.dart';
import '../../../features/video_analysis/presentation/pages/video_analysis_report_page.dart';
import '../../../features/video_analysis/presentation/pages/video_analysis_result_page.dart';
import '../../../features/video_analysis/presentation/pages/video_privacy_page.dart';
import '../../../features/video_analysis/presentation/pages/video_processing_page.dart';
import '../../../features/video_analysis/presentation/pages/video_record_page.dart';
import '../../../features/video_analysis/presentation/pages/video_upload_page.dart';
import '../../../features/video_analysis/presentation/pages/video_upload_preview_page.dart';

final List<RouteBase> appFeatureRoutes = [
  // Sport Discovery Detail Route
  GoRoute(
    path: '/sports/:sportId',
    builder: (context, state) {
      final sportId = state.pathParameters['sportId'] ?? 'cricket';
      return SportDiscoveryPage(sportId: sportId);
    },
  ),

  // Notifications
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

  // AI
  GoRoute(
    path: AppRoutes.ai,
    builder: (context, state) => const AiAssistantPage(),
  ),
  GoRoute(
    path: AppRoutes.aiHistory,
    builder: (context, state) => const AiConversationHistoryPage(),
  ),
  GoRoute(
    path: AppRoutes.aiVoice,
    builder: (context, state) => const AiVoicePage(),
  ),

  // Video Analysis & Performance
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

  // Marketplace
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

  // Sports Feed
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

  // Admin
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
    path: AppRoutes.adminRefunds,
    builder: (context, state) => const AdminRefundReviewPage(),
  ),

  // Player Performance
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

  // Policies & Settings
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
];
