import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../../academies/data/datasources/academy_management_local_data_source.dart';
import '../../domain/entities/coach_availability.dart';
import '../../domain/repositories/coach_availability_repository.dart';

class CoachAvailabilityRepositoryImpl implements CoachAvailabilityRepository {
  final AcademyManagementLocalDataSource _dataSource;

  CoachAvailabilityRepositoryImpl(this._dataSource);

  @override
  Future<Result<List<CoachAvailability>>> getCoachAvailability(
      String coachId) async {
    try {
      final list = await _dataSource.getCoachAvailability(coachId);
      return Result.success(list);
    } catch (e) {
      return Result.failure(UIErrorFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<bool>> updateCoachAvailability(
    String coachId,
    List<CoachAvailability> availabilities,
  ) async {
    return Result.success(true);
  }
}
