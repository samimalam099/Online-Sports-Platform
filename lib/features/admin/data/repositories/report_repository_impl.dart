import '../../domain/entities/platform_report.dart';
import '../../domain/repositories/report_repository.dart';
import '../datasources/admin_local_data_source.dart';

class ReportRepositoryImpl implements ReportRepository {
  final AdminLocalDataSource _dataSource;

  ReportRepositoryImpl(this._dataSource);

  @override
  Future<List<PlatformReport>> getReports({
    String? targetType,
    ReportStatus? status,
  }) {
    return _dataSource.getReports(targetType: targetType, status: status);
  }

  @override
  Future<PlatformReport> updateReportStatus({
    required String reportId,
    required ReportStatus newStatus,
    required String assignedTo,
    String? resolutionNotes,
  }) {
    return _dataSource.updateReportStatus(
      reportId: reportId,
      newStatus: newStatus,
      assignedTo: assignedTo,
      resolutionNotes: resolutionNotes,
    );
  }
}
