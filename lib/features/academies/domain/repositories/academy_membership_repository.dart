import '../../../../core/utils/result.dart';
import '../entities/academy_membership.dart';

abstract class AcademyMembershipRepository {
  Future<Result<List<AcademyMembership>>> getMyMemberships({String? userId});
  Future<Result<AcademyMembership?>> getMembershipById(String id);
  Future<Result<AcademyMembership>> joinAcademy({
    required String userId,
    required String academyId,
    required String sportId,
    required String batchId,
    required String planId,
    required String paymentMethod,
    double? fee,
  });
  Future<Result<AcademyMembership>> renewMembership({
    required String membershipId,
    required String planId,
    required String paymentMethod,
  });
  Future<Result<bool>> leaveAcademy({
    required String membershipId,
    String reason = 'Cancelled by user',
  });
}
