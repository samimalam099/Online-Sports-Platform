import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/utils/admission_price_calculator.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/academy_booking.dart';
import '../../domain/entities/academy_membership.dart';
import '../../domain/entities/booking_enums.dart';
import '../../domain/repositories/academy_admission_repository.dart';
import '../datasources/academy_booking_local_data_source.dart';

class AcademyAdmissionRepositoryImpl implements AcademyAdmissionRepository {
  final AcademyBookingLocalDataSource _localDataSource;

  AcademyAdmissionRepositoryImpl(
      {required AcademyBookingLocalDataSource localDataSource})
      : _localDataSource = localDataSource;

  @override
  Future<Result<bool>> reserveSeat({
    required String academyId,
    required String batchId,
  }) async {
    await Future.delayed(const Duration(milliseconds: 150));
    return Result.success(true);
  }

  @override
  Future<Result<AcademyBooking>> createAdmissionDraft({
    required String academyId,
    required String academyName,
    required String sportName,
    required String batchId,
    required String batchName,
    required String planId,
    required String planName,
    required double basePriceInRupees,
  }) async {
    try {
      final breakdown = AdmissionPriceCalculator.calculateBreakdown(
        basePriceInRupees: basePriceInRupees,
      );

      final booking = AcademyBooking(
        id: 'bk_${DateTime.now().millisecondsSinceEpoch}',
        userId: 'player_001',
        academyId: academyId,
        academyName: academyName,
        type: BookingType.membership,
        sportName: sportName,
        batchName: batchName,
        status: BookingStatus.draft,
        amountInPaise: breakdown['basePaise']!,
        platformFeeInPaise: breakdown['platformFeePaise']!,
        taxInPaise: breakdown['taxPaise']!,
        totalAmountInPaise: breakdown['totalPaise']!,
        createdAt: DateTime.now(),
      );

      await _localDataSource.saveBooking(booking);
      return Result.success(booking);
    } on AppException catch (e) {
      return Result.failure(Failure.fromException(e));
    } catch (e) {
      return Result.failure(UIErrorFailure(
          message: 'Failed to create admission draft: ${e.toString()}'));
    }
  }

  @override
  Future<Result<AcademyMembership>> confirmAdmission({
    required String bookingId,
    required String paymentId,
  }) async {
    try {
      final bookings = await _localDataSource.getBookings();
      final booking = bookings.firstWhere(
        (b) => b.id == bookingId,
        orElse: () => bookings.first,
      );

      final membershipNumber =
          'SP-${(DateTime.now().millisecondsSinceEpoch % 899999) + 100000}';
      final membership = AcademyMembership(
        id: 'mem_${DateTime.now().millisecondsSinceEpoch}',
        membershipNumber: membershipNumber,
        userId: booking.userId,
        academyId: booking.academyId,
        academyName: booking.academyName,
        sportName: booking.sportName,
        batchName: booking.batchName,
        coachName: 'Senior Certified Coach',
        planName: 'Monthly Membership',
        startDate: DateTime.now(),
        endDate: DateTime.now().add(const Duration(days: 30)),
        status: MembershipStatus.active,
        approvalStatus: 'AUTO_APPROVED',
        createdAt: DateTime.now(),
      );

      await _localDataSource.saveMembership(membership);
      await _localDataSource.updateBookingStatus(
          bookingId, BookingStatus.confirmed);

      return Result.success(membership);
    } on AppException catch (e) {
      return Result.failure(Failure.fromException(e));
    } catch (e) {
      return Result.failure(UIErrorFailure(
          message: 'Failed to confirm admission: ${e.toString()}'));
    }
  }
}
