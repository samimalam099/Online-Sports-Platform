abstract class AppRoutes {
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String signUp = '/signup';
  static const String otp = '/otp';
  static const String profileSetup = '/profile-setup';
  static const String sportsOnboarding = '/onboarding/sports';
  static const String publicPlayerProfile = '/players/:id';
  static const String roleSelection = '/role-selection';

  // Shell Tabs
  static const String home = '/home';
  static const String sports = '/sports';
  static const String grounds = '/grounds';
  static const String matches = '/matches';
  static const String player = '/player';

  // Role Dashboard Placeholders
  static const String discoverMap = '/discover/map';
  static const String googleNearbySports = '/google-nearby-sports';
  static const String placeDetail = '/place/:id';
  static const String myAcademies = '/my-academies';
  static const String bookings = '/bookings';
  static const String payments = '/payments';
  static const String academyBookSession = '/academy/:id/book-session';
  static const String coachDashboard = '/coach-dashboard';
  static const String academyOwnerDashboard = '/academy-owner-dashboard';
  static const String groundOwnerDashboard = '/dashboard/ground-owner';
  static const String organizerDashboard = '/organizer/dashboard';
  static const String sellerDashboard = '/dashboard/seller';

  // Dedicated Protected Organizer Module Routes
  static const String organizerSignup = '/organizer/signup';
  static const String organizerLogin = '/organizer/login';
  static const String organizerForgotPassword = '/organizer/forgot-password';
  static const String organizerGroundsAcademies =
      '/organizer/grounds-academies';
  static const String organizerEvents = '/organizer/events';
  static const String organizerEventsCreate = '/organizer/events/create';
  static const String organizerTeams = '/organizer/teams';
  static const String organizerRegistrations = '/organizer/registrations';
  static const String organizerPlayers = '/organizer/players';
  static const String organizerMatches = '/organizer/matches';
  static const String organizerRules = '/organizer/rules';
  static const String organizerSettings = '/organizer/settings';

  // Academies & Bookings
  static const String academies = '/academies';
  static const String academyDetail = '/academy/:id';
  static const String academyJoin = '/academy/:id/join';

  // Ground Detail & Bookings
  static const String groundDetail = '/ground/:id';
  static const String groundBook = '/ground/:id/book';
  static const String groundBookSummary = '/ground/:id/book/summary';
  static const String groundBookConfirmation = '/ground/:id/book/confirmation';
  static const String myGroundBookings = '/ground-bookings';
  static const String groundBookingDetail = '/ground-booking/:id';
  static const String groundAdd = '/grounds/add';
  static const String groundEdit = '/grounds/:id/edit';

  // Coaches & Bookings
  static const String coaches = '/coaches';
  static const String coachDetail = '/coach/:id';
  static const String coachBook = '/coach/:id/book';
  static const String coachBookSummary = '/coach/:id/book/summary';
  static const String coachBookConfirmation = '/coach/:id/book/confirmation';
  static const String myCoachBookings = '/coach-bookings';
  static const String coachBookingDetail = '/coach-booking/:id';

  // Tournaments & Matches
  static const String tournaments = '/tournaments';
  static const String matchDetail = '/match/:id';
  static const String tournamentDetail = '/tournament/:id';
  static const String tournamentFixtures = '/tournament/:id/fixtures';
  static const String tournamentStandings = '/tournament/:id/standings';
  static const String tournamentTeams = '/tournament/:id/teams';
  static const String tournamentRegister = '/tournament/:id/register';
  static const String tournamentRegisterSummary =
      '/tournament/:id/register/summary';
  static const String tournamentRegisterConfirmation =
      '/tournament/:id/register/confirmation';
  static const String teamDetail = '/team/:id';
  static const String createTournamentDetail = '/tournaments/create';
  static const String liveScoring = '/matches/:id/score';
  static const String officialAssignment = '/matches/:id/officials';
  static const String tournamentLeaderboard = '/tournament/:id/leaderboard';
  static const String playerStats = '/tournament/:id/player-stats';
  static const String rescheduleApproval = '/organizer/reschedule-requests';
  static const String myTournaments = '/my-tournaments';
  static const String teamRegistration = '/tournament/:id/team-register';

  // AI & Video
  static const String ai = '/ai';
  static const String aiHistory = '/ai-history';
  static const String videoAnalysis = '/video-analysis';
  static const String videoAnalysisUpload = '/video-analysis/upload';
  static const String videoAnalysisSelectSport =
      '/video-analysis/select-sport-analysis';
  static const String videoAnalysisProcessing =
      '/video-analysis/processing/:id';
  static const String videoAnalysisReport = '/video-analysis/:id';
  static const String videoAnalysisHistory = '/video-analysis/history';
  static const String videoAnalysisProgress = '/video-analysis/progress';

  // Marketplace, Notifications, Settings
  static const String marketplace = '/marketplace';
  static const String marketplaceProducts = '/marketplace/products';
  static const String productDetail = '/product/:id';
  static const String cart = '/cart';
  static const String wishlist = '/wishlist';
  static const String checkout = '/checkout';
  static const String orderConfirmation = '/order-confirmation/:id';
  static const String orders = '/orders';
  static const String orderDetail = '/orders/:id';
  static const String sellerDetail = '/seller/:id';
  static const String notifications = '/notifications';
  static const String notificationSettings = '/notification-settings';
  static const String permissionExplanation =
      '/notification-permission-explanation';
  static const String sportsFeed = '/sports-feed';
  static const String sportsNews = '/sports-news';
  static const String followedEntities = '/followed-entities';

  // Admin & Management
  static const String admin = '/admin';
  static const String adminUsers = '/admin/users';
  static const String adminVerification = '/admin/verification';
  static const String adminReports = '/admin/reports';
  static const String adminAuditLogs = '/admin/audit-logs';
  static const String adminAnalytics = '/admin/analytics';
  static const String adminMarketplace = '/admin/marketplace';
  static const String adminRefunds = '/admin/refunds';

  // Legal Policies & Compliance
  static const String policies = '/policies';
  static const String policyDetail = '/policies/:type';

  // Partner Dashboards
  static const String workspaceSelection = '/workspace-selection';
  static const String academyDashboard = '/academy-dashboard';
  static const String academyPlayers = '/academy/players';
  static const String academyBatches = '/academy/batches';
  static const String academyAttendance = '/academy/attendance';
  static const String coachAvailability = '/coach/availability';
  static const String coachNotes = '/coach/notes';
  static const String coachEarnings = '/coach/earnings';
  static const String organizerCreateTournament =
      '/organizer/create-tournament';
  static const String organizerFixtures = '/organizer/fixtures';

  static const String settings = '/settings';
  static const String notificationDetail = '/notifications/:id';
  static const String matchAlertSettings = '/notification-settings/match';
  static const String tournamentAlertSettings =
      '/notification-settings/tournament';
  static const String academyAlertSettings = '/notification-settings/academy';
  static const String bookingAlertSettings = '/notification-settings/booking';
  static const String marketplaceAlertSettings =
      '/notification-settings/marketplace';

  // Player Performance Intelligence
  static const String playerPerformance = '/player/performance';
  static const String playerTraining = '/player/training';
  static const String playerGoals = '/player/goals';
  static const String playerRecords = '/player/records';
  static const String playerReport = '/player/report';
  static const String playerVideoAnalysisDetail =
      '/player/video-analysis-detail';

  // Centralized Financial Architecture
  static const String wallet = '/wallet';
  static const String subscriptions = '/subscriptions';
  static const String partnerEarnings = '/partner-earnings';
  static const String invoiceDetail = '/invoice-detail';

  // Academy & Coach Management System
  static const String academyAdminDashboard = '/academy/admin';
  static const String playerAcademyDashboard = '/player/academy';
  static const String coachManagementDashboard = '/coach/management-dashboard';

  // India-Wide Sports Ground & Venue System
  static const String venueMap = '/venues/map';
  static const String venueOwnerDashboard = '/venue-owner/dashboard';

  // Local Matches & Tournament Management System
  static const String playerTournamentDashboard = '/player/tournaments';
  static const String organizerTournamentDashboard =
      '/organizer/tournament-dashboard';

  // AI Sports Intelligence System
  static const String aiVoice = '/ai/voice';

  // Sports Marketplace
  static const String productCompare = '/product/compare';
  static const String shipmentTracking = '/marketplace/shipments/tracking';
  static const String returnRequest = '/marketplace/returns/request';
  static const String sellerProducts = '/seller/products';
  static const String sellerInventory = '/seller/inventory';
  static const String sellerOrders = '/seller/orders';

  // Sports Video Analysis System
  static const String performance = '/performance';
  static const String performanceHistory = '/performance/history';
  static const String videos = '/videos';
  static const String videoUpload = '/videos/upload';
  static const String videoRecord = '/videos/record';
  static const String videoShare = '/videos/:id/share';
  static const String videoFeedback = '/videos/:id/feedback';
  static const String videoPrivacy = '/videos/:id/privacy';

  // Coach + Academy Membership System (Phase 25)
  static const String academySports = '/academies/:id/sports';
  static const String academyBatchesDetail = '/academies/:id/batches';
  static const String academyPlans = '/academies/:id/plans';
  static const String academyJoinDetail = '/academies/:id/join';
  static const String membershipCheckout = '/academies/membership/checkout';
  static const String membershipSuccess = '/academies/membership/success';
  static const String myMemberships = '/my-memberships';
  static const String membershipRenewal = '/memberships/:id/renew';
  static const String academyFacilitiesDetail = '/academies/:id/facilities';
  static const String facilityBook = '/facilities/:id/book';
  static const String trainingSessionsDetail =
      '/academies/:id/training-sessions';
  static const String myAttendance = '/my-attendance';
  static const String coachProfileDetail = '/coaches/:id';
  static const String bookCoachDetail = '/coaches/:id/book';
  static const String academyAnnouncementsDetail =
      '/academies/:id/announcements';
}
