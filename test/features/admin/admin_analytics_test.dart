import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/admin/data/datasources/admin_local_data_source.dart';
import 'package:sports_platform/features/admin/data/repositories/admin_analytics_repository_impl.dart';

void main() {
  group('AdminAnalyticsRepository Tests', () {
    late AdminAnalyticsRepositoryImpl repository;

    setUp(() {
      final dataSource = AdminLocalDataSource();
      repository = AdminAnalyticsRepositoryImpl(dataSource);
    });

    test('getAnalyticsForRange returns aggregated metrics', () async {
      final metrics = await repository.getAnalyticsForRange('30d');
      expect(metrics.totalUsers, greaterThan(0));
      expect(metrics.totalAcademies, greaterThan(0));
      expect(metrics.totalCoaches, greaterThan(0));
      expect(metrics.totalRevenueInRupees, greaterThan(0));
    });
  });
}
