import '../entities/admin_analytics_metrics.dart';

abstract class AdminAnalyticsRepository {
  Future<AdminAnalyticsMetrics> getAnalyticsForRange(
      String dateRange); // e.g. "today", "7d", "30d", "90d"
}
