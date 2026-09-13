abstract class ApiEndpoints {
  // System Health Diagnostics
  static const String health = '/health';

  // Auth
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String refreshToken = '/auth/refresh';
  static const String profile = '/auth/me';

  // Sports & Academies
  static const String sports = '/sports';
  static const String academies = '/academies';
  static const String academyDetail = '/academies/{id}';
  static const String academyBookings = '/academies/{id}/bookings';

  // Grounds
  static const String grounds = '/grounds';
  static const String groundDetail = '/grounds/{id}';
  static const String groundBookings = '/grounds/{id}/bookings';

  // Coaches & Matches
  static const String coaches = '/coaches';
  static const String matches = '/matches';
  static const String tournaments = '/tournaments';

  // AI & Media
  static const String aiAssistant = '/ai/chat';
  static const String videoAnalysis = '/ai/video-analysis';
}
