import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/academy_membership.dart';
import '../../domain/repositories/academy_membership_repository.dart';
import '../datasources/academy_booking_local_data_source.dart';

class AcademyMembershipRepositoryImpl implements AcademyMembershipRepository {
  final AcademyBookingLocalDataSource _localDataSource;

  AcademyMembershipRepositoryImpl(
      {required AcademyBookingLocalDataSource localDataSource})
      : _localDataSource = localDataSource;

  @override
  Future<Result<List<AcademyMembership>>> getMyMemberships() async {
    try {
      final list = await _localDataSource.getMemberships();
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
      final list = await _localDataSource.getMemberships();
      try {
        return Result.success(list.firstWhere((m) => m.id == id));
      } catch (_) {
        return Result.success(null);
      }
    } on AppException catch (e) {
      return Result.failure(Failure.fromException(e));
    } catch (e) {
      return Result.failure(UIErrorFailure(
          message: 'Failed to fetch membership details: ${e.toString()}'));
    }
  }
}
