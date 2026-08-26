import '../../../../core/utils/result.dart';
import '../entities/academy_booking.dart';
import '../entities/academy_membership.dart';

abstract class AcademyAdmissionRepository {
  Future<Result<bool>> reserveSeat({
    required String academyId,
    required String batchId,
  });

  Future<Result<AcademyBooking>> createAdmissionDraft({
    required String academyId,
    required String academyName,
    required String sportName,
    required String batchId,
    required String batchName,
    required String planId,
    required String planName,
    required double basePriceInRupees,
  });

  Future<Result<AcademyMembership>> confirmAdmission({
    required String bookingId,
    required String paymentId,
  });
}
