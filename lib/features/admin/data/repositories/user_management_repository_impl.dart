import '../../domain/entities/admin_user.dart';
import '../../domain/entities/user_moderation_action.dart';
import '../../domain/repositories/user_management_repository.dart';
import '../datasources/admin_local_data_source.dart';

class UserManagementRepositoryImpl implements UserManagementRepository {
  final AdminLocalDataSource _dataSource;

  UserManagementRepositoryImpl(this._dataSource);

  @override
  Future<List<AdminUser>> getUsers({
    String? searchQuery,
    AccountStatus? status,
    int page = 1,
    int pageSize = 20,
  }) {
    return _dataSource.getUsers(searchQuery: searchQuery, status: status);
  }

  @override
  Future<AdminUser?> getUserById(String userId) {
    return _dataSource.getUserById(userId);
  }

  @override
  Future<AdminUser> updateUserStatus({
    required String targetUserId,
    required AccountStatus newStatus,
    required String reason,
    required String performedBy,
  }) {
    return _dataSource.updateUserStatus(
      targetUserId: targetUserId,
      newStatus: newStatus,
      reason: reason,
      performedBy: performedBy,
    );
  }

  @override
  Future<List<UserModerationAction>> getUserModerationHistory(String userId) {
    return _dataSource.getUserModerationHistory(userId);
  }

  @override
  Future<void> deleteUser(String userId) {
    return _dataSource.deleteUser(userId);
  }
}
