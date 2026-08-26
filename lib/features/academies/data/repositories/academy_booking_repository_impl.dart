import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/academy_booking.dart';
import '../../domain/entities/booking_enums.dart';
import '../../domain/repositories/academy_booking_repository.dart';
import '../datasources/academy_booking_local_data_source.dart';

class AcademyBookingRepositoryImpl implements AcademyBookingRepository {
  final AcademyBookingLocalDataSource _localDataSource;

  AcademyBookingRepositoryImpl(
      {required AcademyBookingLocalDataSource localDataSource})
      : _localDataSource = localDataSource;

  @override
  Future<Result<List<AcademyBooking>>> getMyBookings() async {
    try {
      final list = await _localDataSource.getBookings();
      return Result.success(list);
    } on AppException catch (e) {
      return Result.failure(Failure.fromException(e));
    } catch (e) {
      return Result.failure(
          UIErrorFailure(message: 'Failed to fetch bookings: ${e.toString()}'));
    }
  }

  @override
  Future<Result<AcademyBooking?>> getBookingById(String id) async {
    try {
      final list = await _localDataSource.getBookings();
      try {
        return Result.success(list.firstWhere((b) => b.id == id));
      } catch (_) {
        return Result.success(null);
      }
    } on AppException catch (e) {
      return Result.failure(Failure.fromException(e));
    } catch (e) {
      return Result.failure(UIErrorFailure(
          message: 'Failed to fetch booking details: ${e.toString()}'));
    }
  }

  @override
  Future<Result<bool>> cancelBooking({
    required String bookingId,
    required String reason,
  }) async {
    try {
      final updated = await _localDataSource.updateBookingStatus(
          bookingId, BookingStatus.cancelled);
      return Result.success(updated);
    } on AppException catch (e) {
      return Result.failure(Failure.fromException(e));
    } catch (e) {
      return Result.failure(
          UIErrorFailure(message: 'Failed to cancel booking: ${e.toString()}'));
    }
  }
}
