import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../data/datasources/admin_local_data_source.dart';
import '../../data/datasources/admin_remote_data_source.dart';
import '../../data/repositories/admin_analytics_repository_impl.dart';
import '../../data/repositories/admin_repository_impl.dart';
import '../../data/repositories/audit_repository_impl.dart';
import '../../data/repositories/report_repository_impl.dart';
import '../../data/repositories/user_management_repository_impl.dart';
import '../../data/repositories/verification_repository_impl.dart';
import '../../domain/entities/admin_analytics_metrics.dart';
import '../../domain/entities/admin_user.dart';
import '../../domain/entities/audit_log.dart';
import '../../domain/entities/platform_report.dart';
import '../../domain/entities/verification_queue_item.dart';
import '../../domain/repositories/admin_analytics_repository.dart';
import '../../domain/repositories/admin_repository.dart';
import '../../domain/repositories/audit_repository.dart';
import '../../domain/repositories/report_repository.dart';
import '../../domain/repositories/user_management_repository.dart';
import '../../domain/repositories/verification_repository.dart';
import '../../domain/services/authorization_service.dart';

// Infrastructure & Service Providers
final adminLocalDataSourceProvider = Provider<AdminLocalDataSource>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return AdminRemoteDataSourceImpl(apiClient);
});

final authorizationServiceProvider = Provider<AuthorizationService>((ref) {
  return AuthorizationService();
});

final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  final ds = ref.watch(adminLocalDataSourceProvider);
  return AdminRepositoryImpl(ds);
});

final userManagementRepositoryProvider =
    Provider<UserManagementRepository>((ref) {
  final ds = ref.watch(adminLocalDataSourceProvider);
  return UserManagementRepositoryImpl(ds);
});

final verificationRepositoryProvider = Provider<VerificationRepository>((ref) {
  final ds = ref.watch(adminLocalDataSourceProvider);
  return VerificationRepositoryImpl(ds);
});

final reportRepositoryProvider = Provider<ReportRepository>((ref) {
  final ds = ref.watch(adminLocalDataSourceProvider);
  return ReportRepositoryImpl(ds);
});

final auditRepositoryProvider = Provider<AuditRepository>((ref) {
  final ds = ref.watch(adminLocalDataSourceProvider);
  return AuditRepositoryImpl(ds);
});

final adminAnalyticsRepositoryProvider =
    Provider<AdminAnalyticsRepository>((ref) {
  final ds = ref.watch(adminLocalDataSourceProvider);
  return AdminAnalyticsRepositoryImpl(ds);
});

// Current Admin User Provider
final currentAdminUserProvider = FutureProvider<AdminUser?>((ref) async {
  final repo = ref.watch(adminRepositoryProvider);
  return repo.getCurrentAdminUser();
});

// Admin Dashboard Provider
final adminDashboardProvider =
    FutureProvider<AdminAnalyticsMetrics>((ref) async {
  final repo = ref.watch(adminRepositoryProvider);
  return repo.getDashboardMetrics();
});

// User Management Notifier
class AdminUsersNotifier extends StateNotifier<AsyncValue<List<AdminUser>>> {
  final UserManagementRepository _repository;
  String? _searchQuery;
  AccountStatus? _status;

  AdminUsersNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadUsers();
  }

  Future<void> loadUsers({String? query, AccountStatus? status}) async {
    try {
      _searchQuery = query ?? _searchQuery;
      _status = status;
      state = const AsyncValue.loading();
      final users = await _repository.getUsers(
        searchQuery: _searchQuery,
        status: _status,
      );
      state = AsyncValue.data(users);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateUserStatus({
    required String targetUserId,
    required AccountStatus newStatus,
    required String reason,
    required String performedBy,
  }) async {
    await _repository.updateUserStatus(
      targetUserId: targetUserId,
      newStatus: newStatus,
      reason: reason,
      performedBy: performedBy,
    );
    await loadUsers();
  }

  Future<void> deleteUser(String userId) async {
    await _repository.deleteUser(userId);
    await loadUsers();
  }
}

final adminUsersNotifierProvider =
    StateNotifierProvider<AdminUsersNotifier, AsyncValue<List<AdminUser>>>(
        (ref) {
  final repo = ref.watch(userManagementRepositoryProvider);
  return AdminUsersNotifier(repo);
});

// Verification Queue Notifier
class AdminVerificationNotifier
    extends StateNotifier<AsyncValue<List<VerificationQueueItem>>> {
  final VerificationRepository _repository;
  String? _entityType;
  VerificationQueueStatus? _status;

  AdminVerificationNotifier(this._repository)
      : super(const AsyncValue.loading()) {
    loadQueue();
  }

  Future<void> loadQueue({
    String? entityType,
    VerificationQueueStatus? status,
  }) async {
    try {
      _entityType = entityType;
      _status = status;
      state = const AsyncValue.loading();
      final items = await _repository.getVerificationQueue(
        entityType: _entityType,
        status: _status,
      );
      state = AsyncValue.data(items);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> approve({
    required String itemId,
    required String reviewedBy,
    String? reason,
  }) async {
    await _repository.approveVerification(
      itemId: itemId,
      reviewedBy: reviewedBy,
      reason: reason,
    );
    await loadQueue(entityType: _entityType, status: _status);
  }

  Future<void> reject({
    required String itemId,
    required String reviewedBy,
    required String reason,
  }) async {
    await _repository.rejectVerification(
      itemId: itemId,
      reviewedBy: reviewedBy,
      reason: reason,
    );
    await loadQueue(entityType: _entityType, status: _status);
  }
}

final adminVerificationNotifierProvider = StateNotifierProvider<
    AdminVerificationNotifier, AsyncValue<List<VerificationQueueItem>>>((ref) {
  final repo = ref.watch(verificationRepositoryProvider);
  return AdminVerificationNotifier(repo);
});

// Reports Notifier
class AdminReportsNotifier
    extends StateNotifier<AsyncValue<List<PlatformReport>>> {
  final ReportRepository _repository;

  AdminReportsNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadReports();
  }

  Future<void> loadReports({String? targetType, ReportStatus? status}) async {
    try {
      state = const AsyncValue.loading();
      final reports = await _repository.getReports(
        targetType: targetType,
        status: status,
      );
      state = AsyncValue.data(reports);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateStatus({
    required String reportId,
    required ReportStatus newStatus,
    required String assignedTo,
    String? notes,
  }) async {
    await _repository.updateReportStatus(
      reportId: reportId,
      newStatus: newStatus,
      assignedTo: assignedTo,
      resolutionNotes: notes,
    );
    await loadReports();
  }
}

final adminReportsNotifierProvider = StateNotifierProvider<AdminReportsNotifier,
    AsyncValue<List<PlatformReport>>>((ref) {
  final repo = ref.watch(reportRepositoryProvider);
  return AdminReportsNotifier(repo);
});

// Audit Logs Provider
final adminAuditLogsProvider = FutureProvider<List<AuditLog>>((ref) async {
  final repo = ref.watch(auditRepositoryProvider);
  return repo.getAuditLogs();
});

// Analytics Provider
final adminAnalyticsProvider =
    FutureProvider.family<AdminAnalyticsMetrics, String>((ref, range) async {
  final repo = ref.watch(adminAnalyticsRepositoryProvider);
  return repo.getAnalyticsForRange(range);
});
