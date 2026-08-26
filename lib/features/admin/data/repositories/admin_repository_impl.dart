import '../../domain/entities/admin_analytics_metrics.dart';
import '../../domain/entities/admin_user.dart';
import '../../domain/repositories/admin_repository.dart';
import '../datasources/admin_local_data_source.dart';

class AdminRepositoryImpl implements AdminRepository {
  final AdminLocalDataSource _dataSource;

  AdminRepositoryImpl(this._dataSource);

  @override
  Future<AdminUser?> getCurrentAdminUser() {
    return _dataSource.getCurrentAdminUser();
  }

  @override
  Future<AdminAnalyticsMetrics> getDashboardMetrics() {
    return _dataSource.getDashboardMetrics();
  }
}
