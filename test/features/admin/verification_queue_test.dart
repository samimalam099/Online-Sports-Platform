import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/admin/data/datasources/admin_local_data_source.dart';
import 'package:sports_platform/features/admin/data/repositories/verification_repository_impl.dart';
import 'package:sports_platform/features/admin/domain/entities/verification_queue_item.dart';

void main() {
  group('VerificationRepository Tests', () {
    late VerificationRepositoryImpl repository;

    setUp(() {
      final dataSource = AdminLocalDataSource();
      repository = VerificationRepositoryImpl(dataSource);
    });

    test('getVerificationQueue returns pending verification requests',
        () async {
      final queue = await repository.getVerificationQueue();
      expect(queue.isNotEmpty, isTrue);
      expect(queue.any((v) => v.entityType == 'academy'), isTrue);
      expect(queue.any((v) => v.entityType == 'coach'), isTrue);
    });

    test('approveVerification updates status to approved', () async {
      final approved = await repository.approveVerification(
        itemId: 'ver_1',
        reviewedBy: 'usr_admin_1',
        reason: 'Documents verified.',
      );

      expect(approved.status, equals(VerificationQueueStatus.approved));
      expect(approved.reviewedBy, equals('usr_admin_1'));
    });

    test('rejectVerification updates status to rejected with reason', () async {
      final rejected = await repository.rejectVerification(
        itemId: 'ver_2',
        reviewedBy: 'usr_admin_1',
        reason: 'Certificate expired.',
      );

      expect(rejected.status, equals(VerificationQueueStatus.rejected));
      expect(rejected.reviewReason, equals('Certificate expired.'));
    });
  });
}
