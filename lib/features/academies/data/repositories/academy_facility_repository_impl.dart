import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/academy_facility.dart';
import '../../domain/repositories/academy_facility_repository.dart';
import '../datasources/academy_management_local_data_source.dart';

class AcademyFacilityRepositoryImpl implements AcademyFacilityRepository {
  final AcademyManagementLocalDataSource _dataSource;

  AcademyFacilityRepositoryImpl(this._dataSource);

  @override
  Future<Result<List<AcademyFacility>>> getFacilitiesForAcademy(
    String academyId, {
    String? sportId,
  }) async {
    try {
      final facilities =
          await _dataSource.getAcademyFacilities(academyId, sportId: sportId);
      return Result.success(facilities);
    } catch (e) {
      return Result.failure(UIErrorFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<AcademyFacility?>> getFacilityById(String facilityId) async {
    try {
      final list = await _dataSource.getAcademyFacilities('academy_101');
      try {
        return Result.success(list.firstWhere((f) => f.id == facilityId));
      } catch (_) {
        return Result.success(null);
      }
    } catch (e) {
      return Result.failure(UIErrorFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<bool>> validateFacilityAccess({
    required String facilityId,
    required String userId,
  }) async {
    try {
      final isValid =
          await _dataSource.validateFacilityAccess(facilityId, userId);
      return Result.success(isValid);
    } catch (e) {
      return Result.failure(UIErrorFailure(message: e.toString()));
    }
  }
}
