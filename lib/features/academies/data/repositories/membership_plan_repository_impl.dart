import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/academy_membership_plan.dart';
import '../../domain/repositories/membership_plan_repository.dart';
import '../datasources/academy_management_local_data_source.dart';

class MembershipPlanRepositoryImpl implements MembershipPlanRepository {
  final AcademyManagementLocalDataSource _dataSource;

  MembershipPlanRepositoryImpl(this._dataSource);

  @override
  Future<Result<List<AcademyMembershipPlan>>> getPlansForAcademy(
    String academyId, {
    String? sportId,
  }) async {
    try {
      final plans =
          await _dataSource.getMembershipPlans(academyId, sportId: sportId);
      return Result.success(plans);
    } catch (e) {
      return Result.failure(UIErrorFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<AcademyMembershipPlan?>> getPlanById(String planId) async {
    try {
      final plans = await _dataSource.getMembershipPlans('academy_101');
      try {
        return Result.success(plans.firstWhere((p) => p.id == planId));
      } catch (_) {
        return Result.success(null);
      }
    } catch (e) {
      return Result.failure(UIErrorFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<AcademyMembershipPlan>> createPlan(
      AcademyMembershipPlan plan) async {
    return Result.success(plan);
  }
}
