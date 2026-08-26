import '../../../../core/utils/result.dart';
import '../entities/academy_booking.dart';

abstract class AcademyBookingRepository {
  Future<Result<List<AcademyBooking>>> getMyBookings();
  Future<Result<AcademyBooking?>> getBookingById(String id);
  Future<Result<bool>> cancelBooking({
    required String bookingId,
    required String reason,
  });
}
