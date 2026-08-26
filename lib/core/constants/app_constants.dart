abstract class AppConstants {
  static const String appName = 'Sports Platform';
  static const String appVersion = '1.0.0';

  // Storage Keys
  static const String authTokenKey = 'AUTH_TOKEN';
  static const String refreshTokenKey = 'REFRESH_TOKEN';
  static const String userIdKey = 'USER_ID';
  static const String themeModeKey = 'THEME_MODE';
  static const String onboardingCompletedKey = 'ONBOARDING_COMPLETED';

  // Pagination defaults
  static const int defaultPageSize = 20;

  // Cache duration
  static const Duration defaultCacheDuration = Duration(minutes: 15);
}
