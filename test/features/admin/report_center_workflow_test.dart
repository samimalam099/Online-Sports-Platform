import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/admin/data/datasources/admin_local_data_source.dart';
import 'package:sports_platform/features/admin/data/repositories/report_repository_impl.dart';
import 'package:sports_platform/features/admin/domain/entities/platform_report.dart';

void main() {
  group('ReportRepository Tests', () {
    late ReportRepositoryImpl repository;

    setUp(() {
      final dataSource = AdminLocalDataSource();
      repository = ReportRepositoryImpl(dataSource);
    });

    test('getReports returns active platform reports', () async {
      final reports = await repository.getReports();
      expect(reports.isNotEmpty, isTrue);
      expect(reports.first.category.isNotEmpty, isTrue);
    });

    test('updateReportStatus resolves report with notes', () async {
      final resolved = await repository.updateReportStatus(
        reportId: 'rep_1',
        newStatus: ReportStatus.resolved,
        assignedTo: 'usr_admin_1',
        resolutionNotes: 'Coach warned.',
      );

      expect(resolved.status, equals(ReportStatus.resolved));
      expect(resolved.assignedTo, equals('usr_admin_1'));
      expect(resolved.resolutionNotes, equals('Coach warned.'));
    });
  });
}
