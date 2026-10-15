import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/academy_membership.dart';
import '../../domain/repositories/academy_membership_repository.dart';
import '../datasources/academy_management_local_data_source.dart';

import '../datasources/academy_remote_data_source.dart';

class AcademyMembershipRepositoryImpl implements AcademyMembershipRepository {
  final AcademyManagementLocalDataSource _dataSource;
  final AcademyRemoteDataSource? _remoteDataSource;

  AcademyMembershipRepositoryImpl(this._dataSource, [this._remoteDataSource]);

  @override
  Future<Result<List<AcademyMembership>>> getMyMemberships(
      {String? userId}) async {
    try {
      final r = _remoteDataSource;
      if (r != null) {
        try {
          final remoteList = await r.fetchMyMemberships();
          return Result.success(remoteList);
        } catch (_) {}
      }
      final list = await _dataSource.getPlayerMemberships(userId ?? 'usr_101');
      return Result.success(list);
    } on AppException catch (e) {
      return Result.failure(Failure.fromException(e));
    } catch (e) {
      return Result.failure(UIErrorFailure(
          message: 'Failed to fetch memberships: ${e.toString()}'));
    }
  }

  @override
  Future<Result<AcademyMembership?>> getMembershipById(String id) async {
    try {
      final res = await getMyMemberships();
      final list = res.dataOrNull ?? [];
      try {
        return Result.success(list.firstWhere((m) => m.id == id));
      } catch (_) {
        return Result.success(null);
      }
    } catch (e) {
      return Result.failure(UIErrorFailure(
          message: 'Failed to fetch membership: ${e.toString()}'));
    }
  }

  @override
  Future<Result<AcademyMembership>> joinAcademy({
    required String userId,
    required String academyId,
    required String sportId,
    required String batchId,
    required String planId,
    required String paymentMethod,
    double? fee,
  }) async {
    try {
      final r = _remoteDataSource;
      if (r != null) {
        try {
          await r.joinAcademy(
            academyId: academyId,
            sportId: sportId,
            fee: fee ?? 500,
            planName: planId,
          );
        } catch (_) {}
      }
      final membership = await _dataSource.joinAcademy(
        playerId: userId,
        academyId: academyId,
        sportId: sportId,
        batchId: batchId,
        planId: planId,
        paymentMethod: paymentMethod,
      );
      return Result.success(membership);
    } catch (e) {
      return Result.failure(UIErrorFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<AcademyMembership>> renewMembership({
    required String membershipId,
    required String planId,
    required String paymentMethod,
  }) async {
    try {
      final membership = await _dataSource.renewMembership(
        membershipId: membershipId,
        planId: planId,
      );
      return Result.success(membership);
    } catch (e) {
      return Result.failure(UIErrorFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<bool>> leaveAcademy({
    required String membershipId,
    String reason = 'Cancelled by user',
  }) async {
    try {
      final r = _remoteDataSource;
      if (r != null) {
        try {
          final ok = await r.leaveAcademy(membershipId);
          if (ok) return Result.success(true);
        } catch (_) {}
      }
      final success = await _dataSource.leaveAcademy(membershipId);
      return Result.success(success);
    } catch (e) {
      return Result.failure(UIErrorFailure(message: e.toString()));
    }
  }
}
