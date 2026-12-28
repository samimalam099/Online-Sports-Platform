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

  // Universal Search
  static const String search = '/search';

  // Excel Exports
  static const String exportOrganizerTournaments = '/exports/organizer/tournaments';
  static const String exportOrganizerTournamentReport =
      '/exports/organizer/tournaments/{id}/report';
  static const String exportOrganizerSportReport =
      '/exports/organizer/sports/{sport}/report';
  static const String exportGroundOwnerGrounds = '/exports/ground-owner/grounds';
  static const String exportGroundOwnerBookings = '/exports/ground-owner/bookings';
  static const String exportGroundOwnerSchedule = '/exports/ground-owner/schedule';
  static const String exportGroundOwnerPayments = '/exports/ground-owner/payments';
  static const String exportAcademyOwnerAcademies = '/exports/academy-owner/academies';
  static const String exportAcademyReport =
      '/exports/academy-owner/academies/{id}/report';
}
