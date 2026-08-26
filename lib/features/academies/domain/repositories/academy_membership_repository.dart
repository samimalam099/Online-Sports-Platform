import '../../../../core/utils/result.dart';
import '../entities/academy_membership.dart';

abstract class AcademyMembershipRepository {
  Future<Result<List<AcademyMembership>>> getMyMemberships();
  Future<Result<AcademyMembership?>> getMembershipById(String id);
}
