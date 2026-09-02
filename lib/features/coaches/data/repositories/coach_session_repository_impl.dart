import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../../academies/data/datasources/academy_management_local_data_source.dart';
import '../../domain/entities/coach_booking.dart';
import '../../domain/repositories/coach_session_repository.dart';

class CoachSessionRepositoryImpl implements CoachSessionRepository {
  final AcademyManagementLocalDataSource _dataSource;

  CoachSessionRepositoryImpl(this._dataSource);

  @override
  Future<Result<CoachBooking>> bookCoachSession({
    required String coachId,
    required String playerId,
    required String sportId,
    required String date,
    required String startTime,
    required String endTime,
    required double price,
    String? venueId,
  }) async {
    try {
      final booking = await _dataSource.bookCoachSession(
        coachId: coachId,
        playerId: playerId,
        sportId: sportId,
        date: date,
        startTime: startTime,
        endTime: endTime,
        price: price,
        venueId: venueId,
      );
      return Result.success(booking);
    } catch (e) {
      return Result.failure(UIErrorFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<List<CoachBooking>>> getPlayerCoachSessions(
      String playerId) async {
    try {
      final list = await _dataSource.getCoachBookings(playerId, isCoach: false);
      return Result.success(list);
    } catch (e) {
      return Result.failure(UIErrorFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<List<CoachBooking>>> getCoachSessions(String coachId) async {
    try {
      final list = await _dataSource.getCoachBookings(coachId, isCoach: true);
      return Result.success(list);
    } catch (e) {
      return Result.failure(UIErrorFailure(message: e.toString()));
    }
  }
}
