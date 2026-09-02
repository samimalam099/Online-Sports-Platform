import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/academy_membership.dart';
import '../../domain/repositories/academy_membership_repository.dart';
import '../datasources/academy_management_local_data_source.dart';

class AcademyMembershipRepositoryImpl implements AcademyMembershipRepository {
  final AcademyManagementLocalDataSource _dataSource;

  AcademyMembershipRepositoryImpl(this._dataSource);

  @override
  Future<Result<List<AcademyMembership>>> getMyMemberships(
      {String? userId}) async {
    try {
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
      final list = await _dataSource.getPlayerMemberships('usr_101');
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
  }) async {
    try {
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
    required String reason,
  }) async {
    try {
      final success = await _dataSource.leaveAcademy(membershipId);
      return Result.success(success);
    } catch (e) {
      return Result.failure(UIErrorFailure(message: e.toString()));
    }
  }
}
