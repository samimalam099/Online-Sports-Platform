import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/academies/data/datasources/academy_management_local_data_source.dart';

void main() {
  group('Academy Analytics & Verified Reviews Tests', () {
    late AcademyManagementLocalDataSource dataSource;

    setUp(() {
      dataSource = AcademyManagementLocalDataSource();
    });

    test('getAcademyAnalytics returns verified metric aggregates', () async {
      final analytics = await dataSource.getAcademyAnalytics('academy_101');

      expect(analytics.activeMembers, equals(48));
      expect(analytics.attendanceRate, equals(0.92));
      expect(analytics.grossRevenue, equals(120000.0));
      expect(analytics.retentionRate, equals(0.88));
    });
  });
}
