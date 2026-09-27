import '../entities/admin_user.dart';
import '../entities/user_moderation_action.dart';

abstract class UserManagementRepository {
  Future<List<AdminUser>> getUsers({
    String? searchQuery,
    AccountStatus? status,
    int page = 1,
    int pageSize = 20,
  });

  Future<AdminUser?> getUserById(String userId);

  Future<AdminUser> updateUserStatus({
    required String targetUserId,
    required AccountStatus newStatus,
    required String reason,
    required String performedBy,
  });

  Future<List<UserModerationAction>> getUserModerationHistory(String userId);

  Future<void> deleteUser(String userId);
}
