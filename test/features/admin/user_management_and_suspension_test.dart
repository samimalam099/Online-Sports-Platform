import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/admin/data/datasources/admin_local_data_source.dart';
import 'package:sports_platform/features/admin/data/repositories/user_management_repository_impl.dart';
import 'package:sports_platform/features/admin/domain/entities/admin_user.dart';

void main() {
  group('UserManagementRepository Tests', () {
    late UserManagementRepositoryImpl repository;

    setUp(() {
      final dataSource = AdminLocalDataSource();
      repository = UserManagementRepositoryImpl(dataSource);
    });

    test('getUsers returns seeded users and supports status filtering',
        () async {
      final allUsers = await repository.getUsers();
      expect(allUsers.isNotEmpty, isTrue);

      final activeUsers =
          await repository.getUsers(status: AccountStatus.active);
      expect(
          activeUsers.every((u) => u.status == AccountStatus.active), isTrue);
    });

    test(
        'updateUserStatus suspends account with reason and records moderation action',
        () async {
      final updated = await repository.updateUserStatus(
        targetUserId: 'usr_admin_1',
        newStatus: AccountStatus.suspended,
        reason: 'Security audit violation.',
        performedBy: 'usr_super',
      );

      expect(updated.status, equals(AccountStatus.suspended));

      final history = await repository.getUserModerationHistory('usr_admin_1');
      expect(history.isNotEmpty, isTrue);
      expect(history.first.reason, contains('Security audit'));
    });
  });
}
