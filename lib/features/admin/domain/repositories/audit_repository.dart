import '../entities/audit_log.dart';

abstract class AuditRepository {
  Future<List<AuditLog>> getAuditLogs({
    String? actorUserId,
    String? action,
    String? entityType,
    int page = 1,
    int pageSize = 20,
  });

  Future<void> recordAuditLog(AuditLog log);
}
