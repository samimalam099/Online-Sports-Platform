import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/admin_analytics_metrics.dart';
import '../../domain/entities/admin_user.dart';
import '../../domain/entities/audit_log.dart';
import '../../domain/entities/rbac_models.dart';
import '../../domain/entities/verification_queue_item.dart';
import 'admin_local_data_source.dart';

class AdminRemoteDataSourceImpl extends AdminLocalDataSource {
  final ApiClient _apiClient;

  AdminRemoteDataSourceImpl(this._apiClient) : super();

  List<dynamic> _unwrapList(dynamic res) {
    if (res == null) return [];
    if (res is List) return res;
    if (res is Map) {
      if (res['data'] is List) return res['data'] as List;
      if (res['data'] is Map && (res['data'] as Map)['data'] is List) {
        return (res['data'] as Map)['data'] as List;
      }
    }
    return [];
  }

  Map<String, dynamic>? _unwrapObject(dynamic res) {
    if (res == null || res is! Map) return null;
    var current = Map<String, dynamic>.from(res);
    while (current.containsKey('data') && current['data'] is Map) {
      current = Map<String, dynamic>.from(current['data'] as Map);
    }
    return current;
  }

  @override
  Future<AdminUser?> getCurrentAdminUser() async {
    try {
      final res = await _apiClient.get('/auth/me');
      final obj = _unwrapObject(res);
      if (obj != null) {
        final id = (obj['id'] ?? '').toString();
        final roleStr = (obj['role'] ?? '').toString().toUpperCase();
        final rolesRaw = obj['roles'];
        final hasAdminRole = roleStr == 'ADMIN' ||
            (rolesRaw is List &&
                rolesRaw.any((r) => r.toString().toUpperCase() == 'ADMIN'));

        if (id.isNotEmpty && hasAdminRole) {
          final name = (obj['name'] ?? 'Admin').toString();
          final email = (obj['email'] ?? '').toString();
          final mobile = obj['mobile']?.toString() ?? '';

          const superAdminRole = Role(
            id: 'r_superadmin',
            name: 'SuperAdmin',
            description: 'Full administrative permissions',
            permissions: Permission.allPermissions,
          );

          return AdminUser(
            id: id,
            name: name,
            email: email,
            phone: mobile,
            status: AccountStatus.active,
            roles: const [superAdminRole],
            registeredAt: DateTime.now(),
            lastLoginAt: DateTime.now(),
          );
        }
      }
    } catch (_) {}
    return null;
  }

  @override
  Future<AdminAnalyticsMetrics> getDashboardMetrics() async {
    try {
      final res = await _apiClient.get('/admin/dashboard/stats');
      final obj = _unwrapObject(res);
      if (obj != null) {
        final overview = obj['overview'] is Map ? obj['overview'] as Map : obj;
        return AdminAnalyticsMetrics(
          totalUsers: (overview['totalUsers'] as num?)?.toInt() ?? 0,
          activeUsers: (overview['activeUsers'] as num?)?.toInt() ?? 0,
          newRegistrations: (overview['newRegistrations'] as num?)?.toInt() ?? 0,
          totalAcademies: (overview['totalAcademies'] as num?)?.toInt() ?? 0,
          totalCoaches: (overview['totalCoaches'] as num?)?.toInt() ?? 0,
          totalVenues: (overview['totalVenues'] ?? overview['totalGrounds'] as num?)?.toInt() ?? 0,
          totalTournaments: (overview['totalTournaments'] as num?)?.toInt() ?? 0,
          totalOrders: (overview['totalOrders'] as num?)?.toInt() ?? 0,
          totalRevenueInRupees: (overview['totalRevenue'] as num?)?.toDouble() ?? 0.0,
          pendingVerifications: (overview['pendingVerifications'] as num?)?.toInt() ?? 0,
          openReports: (overview['openReports'] ?? overview['activeReports'] as num?)?.toInt() ?? 0,
        );
      }
    } catch (e) {
      if (e is AppException) rethrow;
    }
    return super.getDashboardMetrics();
  }

  @override
  Future<List<AdminUser>> getUsers({String? searchQuery, AccountStatus? status}) async {
    try {
      final queryParams = <String, dynamic>{
        'limit': 100,
      };
      if (searchQuery != null && searchQuery.isNotEmpty) queryParams['search'] = searchQuery;
      if (status != null) {
        if (status == AccountStatus.active) queryParams['isActive'] = 'true';
        if (status == AccountStatus.suspended || status == AccountStatus.deactivated) queryParams['isActive'] = 'false';
      }

      final res = await _apiClient.get('/admin/users', queryParameters: queryParams);
      final rawList = _unwrapList(res);

      return rawList.whereType<Map>().map((u) {
        final id = (u['id'] ?? '').toString();
        final name = (u['name'] ?? 'User').toString();
        final email = (u['email'] ?? '').toString();
        final mobile = (u['mobile'] ?? '').toString();
        final isActive = u['isActive'] != false;
        final roleStr = (u['role'] ?? 'PLAYER').toString();
        final dtCreated = u['createdAt'] != null ? DateTime.parse(u['createdAt'].toString()) : DateTime.now();

        return AdminUser(
          id: id,
          name: name,
          email: email,
          phone: mobile,
          status: isActive ? AccountStatus.active : AccountStatus.suspended,
          roles: [
            Role(
              id: 'r_${roleStr.toLowerCase()}',
              name: roleStr,
              description: '$roleStr Account',
              permissions: const [],
            )
          ],
          registeredAt: dtCreated,
          lastLoginAt: dtCreated,
        );
      }).toList();
    } catch (_) {
      return super.getUsers(searchQuery: searchQuery, status: status);
    }
  }

  @override
  Future<AdminUser> updateUserStatus({
    required String targetUserId,
    required AccountStatus newStatus,
    required String reason,
    required String performedBy,
  }) async {
    try {
      final res = await _apiClient.patch('/admin/users/$targetUserId/status', data: {
        'isActive': newStatus == AccountStatus.active,
        'reason': reason,
      });
      final obj = _unwrapObject(res);
      if (obj != null) {
        final roleStr = (obj['role'] ?? 'PLAYER').toString();
        return AdminUser(
          id: targetUserId,
          name: (obj['name'] ?? 'User').toString(),
          email: (obj['email'] ?? '').toString(),
          phone: (obj['mobile'] ?? '').toString(),
          status: newStatus,
          roles: [
            Role(
              id: 'r_${roleStr.toLowerCase()}',
              name: roleStr,
              description: '$roleStr Account',
              permissions: const [],
            )
          ],
          registeredAt: DateTime.now(),
          lastLoginAt: DateTime.now(),
        );
      }
    } catch (_) {}
    return super.updateUserStatus(
      targetUserId: targetUserId,
      newStatus: newStatus,
      reason: reason,
      performedBy: performedBy,
    );
  }

  @override
  Future<void> deleteUser(String userId) async {
    try {
      await _apiClient.delete('/admin/users/$userId');
    } catch (_) {}
  }

  @override
  Future<List<VerificationQueueItem>> getVerificationQueue({
    String? entityType,
    VerificationQueueStatus? status,
  }) async {
    try {
      final res = await _apiClient.get('/admin/grounds/verification-requests');
      final rawList = _unwrapList(res);

      if (rawList.isNotEmpty) {
        return rawList.whereType<Map>().map((v) {
          final id = (v['id'] ?? '').toString();
          final name = (v['name'] ?? 'Sports Ground').toString();
          final st = (v['verificationStatus'] ?? 'PENDING_VERIFICATION').toString();

          VerificationQueueStatus qStatus = VerificationQueueStatus.pending;
          if (st == 'VERIFIED') qStatus = VerificationQueueStatus.approved;
          if (st == 'REJECTED') qStatus = VerificationQueueStatus.rejected;

          return VerificationQueueItem(
            id: id,
            entityType: 'Venue',
            entityId: id,
            entityName: name,
            verificationType: 'Ground Listing',
            status: qStatus,
            submittedAt: DateTime.now(),
            priority: 1,
            metadata: {'city': v['city'], 'ownerId': v['ownerId']},
          );
        }).toList();
      }
    } catch (_) {}
    return super.getVerificationQueue(entityType: entityType, status: status);
  }

  @override
  Future<VerificationQueueItem> updateVerificationStatus({
    required String itemId,
    required VerificationQueueStatus status,
    required String reviewedBy,
    String? reason,
  }) async {
    try {
      if (status == VerificationQueueStatus.approved) {
        await _apiClient.patch('/admin/grounds/$itemId/verify');
      } else if (status == VerificationQueueStatus.rejected) {
        await _apiClient.patch('/admin/grounds/$itemId/reject', data: {'reason': reason ?? 'Verification rejected'});
      }
    } catch (_) {}
    return super.updateVerificationStatus(
      itemId: itemId,
      status: status,
      reviewedBy: reviewedBy,
      reason: reason,
    );
  }

  @override
  Future<List<AuditLog>> getAuditLogs() async {
    try {
      final res = await _apiClient.get('/admin/audit-logs');
      final rawList = _unwrapList(res);
      if (rawList.isNotEmpty) {
        return rawList.whereType<Map>().map((l) {
          return AuditLog(
            id: (l['id'] ?? '').toString(),
            actorUserId: (l['adminId'] ?? l['userId'] ?? '').toString(),
            action: (l['action'] ?? 'ACTION').toString(),
            entityType: (l['resourceType'] ?? l['entityType'] ?? 'Resource').toString(),
            entityId: (l['resourceId'] ?? l['entityId'] ?? '').toString(),
            timestamp: DateTime.tryParse(l['createdAt']?.toString() ?? '') ?? DateTime.now(),
            ipMetadata: (l['ipAddress'] ?? l['ip'] ?? l['clientIp'] ?? '127.0.0.1').toString(),
            reason: (l['reason'] ?? '').toString(),
          );
        }).toList();
      }
    } catch (e) {
      if (e is AppException) rethrow;
    }
    return super.getAuditLogs();
  }
}
