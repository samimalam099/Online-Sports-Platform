import '../../domain/entities/admin_analytics_metrics.dart';
import '../../domain/repositories/admin_analytics_repository.dart';
import '../datasources/admin_local_data_source.dart';

class AdminAnalyticsRepositoryImpl implements AdminAnalyticsRepository {
  final AdminLocalDataSource _dataSource;

  AdminAnalyticsRepositoryImpl(this._dataSource);

  @override
  Future<AdminAnalyticsMetrics> getAnalyticsForRange(String dateRange) {
    return _dataSource.getDashboardMetrics();
  }
}
