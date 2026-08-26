import '../entities/platform_report.dart';

abstract class ReportRepository {
  Future<List<PlatformReport>> getReports({
    String? targetType,
    ReportStatus? status,
  });

  Future<PlatformReport> updateReportStatus({
    required String reportId,
    required ReportStatus newStatus,
    required String assignedTo,
    String? resolutionNotes,
  });
}
