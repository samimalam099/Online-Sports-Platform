import '../../../../core/utils/result.dart';
import '../entities/academy_membership_plan.dart';

abstract class MembershipPlanRepository {
  Future<Result<List<AcademyMembershipPlan>>> getPlansForAcademy(
    String academyId, {
    String? sportId,
  });
  Future<Result<AcademyMembershipPlan?>> getPlanById(String planId);
  Future<Result<AcademyMembershipPlan>> createPlan(AcademyMembershipPlan plan);
}
