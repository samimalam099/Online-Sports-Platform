import '../../domain/entities/admin_analytics_metrics.dart';
import '../../domain/entities/admin_user.dart';
import '../../domain/entities/audit_log.dart';
import '../../domain/entities/platform_report.dart';
import '../../domain/entities/rbac_models.dart';
import '../../domain/entities/user_moderation_action.dart';
import '../../domain/entities/verification_queue_item.dart';

class AdminLocalDataSource {
  final List<AdminUser> _users = [];
  final List<UserModerationAction> _moderationActions = [];
  final List<VerificationQueueItem> _verificationItems = [];
  final List<PlatformReport> _reports = [];
  final List<AuditLog> _auditLogs = [];

  late final Role _superAdminRole;
  late final Role _moderatorRole;
  late final Role _financeRole;

  AdminLocalDataSource() {
    _initRoles();
    _seedData();
  }

  void _initRoles() {
    _superAdminRole = const Role(
      id: 'r_superadmin',
      name: 'SuperAdmin',
      description:
          'Full administrative permissions across all platform modules',
      permissions: Permission.allPermissions,
    );

    _moderatorRole = const Role(
      id: 'r_moderator',
      name: 'Moderator',
      description:
          'Moderates user content, reports, reviews, and verifications',
      permissions: [
        Permission.usersRead,
        Permission.usersUpdate,
        Permission.academiesRead,
        Permission.academiesVerify,
        Permission.coachesRead,
        Permission.coachesVerify,
        Permission.venuesRead,
        Permission.venuesVerify,
        Permission.reviewsModerate,
        Permission.reportsManage,
      ],
    );

    _financeRole = const Role(
      id: 'r_finance',
      name: 'FinanceManager',
      description:
          'Access to financial revenue dashboards and marketplace orders',
      permissions: [
        Permission.ordersRead,
        Permission.analyticsRead,
        Permission.auditRead,
      ],
    );
  }

  Role get superAdminRole => _superAdminRole;
  Role get moderatorRole => _moderatorRole;
  Role get financeRole => _financeRole;

  void _seedData() {
    // Clean production state: all admin data persisted in backend
  }

  Future<AdminUser?> getCurrentAdminUser() async {
    return _users.isNotEmpty ? _users.first : null;
  }

  Future<AdminAnalyticsMetrics> getDashboardMetrics() async {
    return const AdminAnalyticsMetrics(
      totalUsers: 0,
      activeUsers: 0,
      newRegistrations: 0,
      totalAcademies: 0,
      totalCoaches: 0,
      totalVenues: 0,
      totalTournaments: 0,
      totalOrders: 0,
      totalRevenueInRupees: 0.0,
      pendingVerifications: 0,
      openReports: 0,
    );
  }

  Future<List<AdminUser>> getUsers({
    String? searchQuery,
    AccountStatus? status,
  }) async {
    var result = List<AdminUser>.from(_users);
    if (searchQuery != null && searchQuery.isNotEmpty) {
      final q = searchQuery.toLowerCase();
      result = result
          .where((u) =>
              u.name.toLowerCase().contains(q) ||
              u.email.toLowerCase().contains(q))
          .toList();
    }
    if (status != null) {
      result = result.where((u) => u.status == status).toList();
    }
    return result;
  }

  Future<AdminUser?> getUserById(String userId) async {
    try {
      return _users.firstWhere((u) => u.id == userId);
    } catch (_) {
      return null;
    }
  }

  Future<AdminUser> updateUserStatus({
    required String targetUserId,
    required AccountStatus newStatus,
    required String reason,
    required String performedBy,
  }) async {
    final idx = _users.indexWhere((u) => u.id == targetUserId);
    if (idx < 0) throw Exception('User not found');

    final oldUser = _users[idx];
    final updatedUser = oldUser.copyWith(status: newStatus);
    _users[idx] = updatedUser;

    final action = UserModerationAction(
      id: 'mod_${DateTime.now().millisecondsSinceEpoch}',
      userId: targetUserId,
      action: newStatus.name,
      reason: reason,
      performedBy: performedBy,
      createdAt: DateTime.now(),
    );
    _moderationActions.add(action);

    _auditLogs.insert(
      0,
      AuditLog(
        id: 'audit_${DateTime.now().millisecondsSinceEpoch}',
        actorUserId: performedBy,
        action: 'User Status Updated to ${newStatus.name}',
        entityType: 'user',
        entityId: targetUserId,
        before: {'status': oldUser.status.name},
        after: {'status': newStatus.name},
        timestamp: DateTime.now(),
        reason: reason,
      ),
    );

    return updatedUser;
  }

  Future<List<UserModerationAction>> getUserModerationHistory(
      String userId) async {
    return _moderationActions.where((a) => a.userId == userId).toList();
  }

  Future<List<VerificationQueueItem>> getVerificationQueue({
    String? entityType,
    VerificationQueueStatus? status,
  }) async {
    var result = List<VerificationQueueItem>.from(_verificationItems);
    if (entityType != null) {
      result = result.where((v) => v.entityType == entityType).toList();
    }
    if (status != null) {
      result = result.where((v) => v.status == status).toList();
    }
    return result;
  }

  Future<VerificationQueueItem> updateVerificationStatus({
    required String itemId,
    required VerificationQueueStatus status,
    required String reviewedBy,
    String? reason,
  }) async {
    final idx = _verificationItems.indexWhere((v) => v.id == itemId);
    if (idx < 0) throw Exception('Verification queue item not found');

    final oldItem = _verificationItems[idx];
    final updated = oldItem.copyWith(
      status: status,
      reviewedBy: reviewedBy,
      reviewReason: reason,
    );
    _verificationItems[idx] = updated;

    _auditLogs.insert(
      0,
      AuditLog(
        id: 'audit_${DateTime.now().millisecondsSinceEpoch}',
        actorUserId: reviewedBy,
        action: 'Verification ${status.name.toUpperCase()}',
        entityType: oldItem.entityType,
        entityId: oldItem.entityId,
        before: {'status': oldItem.status.name},
        after: {'status': status.name},
        timestamp: DateTime.now(),
        reason: reason ?? 'Verification review decision.',
      ),
    );

    return updated;
  }

  Future<List<PlatformReport>> getReports({
    String? targetType,
    ReportStatus? status,
  }) async {
    var result = List<PlatformReport>.from(_reports);
    if (targetType != null) {
      result = result.where((r) => r.targetType == targetType).toList();
    }
    if (status != null) {
      result = result.where((r) => r.status == status).toList();
    }
    return result;
  }

  Future<PlatformReport> updateReportStatus({
    required String reportId,
    required ReportStatus newStatus,
    required String assignedTo,
    String? resolutionNotes,
  }) async {
    final idx = _reports.indexWhere((r) => r.id == reportId);
    if (idx < 0) throw Exception('Report not found');

    final oldReport = _reports[idx];
    final updated = oldReport.copyWith(
      status: newStatus,
      assignedTo: assignedTo,
      resolutionNotes: resolutionNotes,
      resolvedAt: newStatus == ReportStatus.resolved ? DateTime.now() : null,
    );
    _reports[idx] = updated;

    _auditLogs.insert(
      0,
      AuditLog(
        id: 'audit_${DateTime.now().millisecondsSinceEpoch}',
        actorUserId: assignedTo,
        action: 'Report Status Changed to ${newStatus.name}',
        entityType: 'report',
        entityId: reportId,
        before: {'status': oldReport.status.name},
        after: {'status': newStatus.name},
        timestamp: DateTime.now(),
        reason: resolutionNotes ?? 'Report status update',
      ),
    );

    return updated;
  }

  Future<List<AuditLog>> getAuditLogs() async {
    return List<AuditLog>.from(_auditLogs);
  }

  Future<void> recordAuditLog(AuditLog log) async {
    _auditLogs.insert(0, log);
  }

  Future<void> deleteUser(String userId) async {
    _users.removeWhere((u) => u.id == userId);
  }
}
