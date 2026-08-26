import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/admin/data/datasources/admin_local_data_source.dart';
import 'package:sports_platform/features/admin/data/repositories/audit_repository_impl.dart';
import 'package:sports_platform/features/admin/domain/entities/audit_log.dart';

void main() {
  group('AuditRepository Immutability & Logging Tests', () {
    late AuditRepositoryImpl repository;

    setUp(() {
      final dataSource = AdminLocalDataSource();
      repository = AuditRepositoryImpl(dataSource);
    });

    test('getAuditLogs returns audit trail', () async {
      final logs = await repository.getAuditLogs();
      expect(logs.isNotEmpty, isTrue);
      expect(logs.first.action.isNotEmpty, isTrue);
      expect(logs.first.reason.isNotEmpty, isTrue);
    });

    test('recordAuditLog appends new immutable log entry', () async {
      final newLog = AuditLog(
        id: 'audit_test_1',
        actorUserId: 'usr_admin_1',
        action: 'Tournament Cancelled',
        entityType: 'tournament',
        entityId: 'tourn_55',
        timestamp: DateTime.now(),
        reason: 'Severe weather advisory.',
      );

      await repository.recordAuditLog(newLog);
      final logs = await repository.getAuditLogs();
      expect(logs.first.id, equals('audit_test_1'));
      expect(logs.first.reason, contains('weather advisory'));
    });
  });
}
