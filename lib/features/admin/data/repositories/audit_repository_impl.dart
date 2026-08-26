import '../../domain/entities/audit_log.dart';
import '../../domain/repositories/audit_repository.dart';
import '../datasources/admin_local_data_source.dart';

class AuditRepositoryImpl implements AuditRepository {
  final AdminLocalDataSource _dataSource;

  AuditRepositoryImpl(this._dataSource);

  @override
  Future<List<AuditLog>> getAuditLogs({
    String? actorUserId,
    String? action,
    String? entityType,
    int page = 1,
    int pageSize = 20,
  }) {
    return _dataSource.getAuditLogs();
  }

  @override
  Future<void> recordAuditLog(AuditLog log) {
    return _dataSource.recordAuditLog(log);
  }
}
