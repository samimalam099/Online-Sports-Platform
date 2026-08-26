import '../entities/admin_analytics_metrics.dart';
import '../entities/admin_user.dart';

abstract class AdminRepository {
  Future<AdminUser?> getCurrentAdminUser();
  Future<AdminAnalyticsMetrics> getDashboardMetrics();
}
