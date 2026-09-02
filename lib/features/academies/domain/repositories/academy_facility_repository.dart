import '../../../../core/utils/result.dart';
import '../entities/academy_facility.dart';

abstract class AcademyFacilityRepository {
  Future<Result<List<AcademyFacility>>> getFacilitiesForAcademy(
    String academyId, {
    String? sportId,
  });
  Future<Result<AcademyFacility?>> getFacilityById(String facilityId);
  Future<Result<bool>> validateFacilityAccess({
    required String facilityId,
    required String userId,
  });
}
