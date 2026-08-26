import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/academies/data/datasources/academy_booking_local_data_source.dart';
import 'package:sports_platform/features/academies/data/repositories/academy_admission_repository_impl.dart';
import 'package:sports_platform/features/academies/domain/entities/booking_enums.dart';

void main() {
  late AcademyBookingLocalDataSource localDataSource;
  late AcademyAdmissionRepositoryImpl repository;

  setUp(() {
    localDataSource = AcademyBookingLocalDataSourceImpl();
    repository =
        AcademyAdmissionRepositoryImpl(localDataSource: localDataSource);
  });

  group('AcademyAdmissionRepository Tests', () {
    test('reserveSeat returns true', () async {
      final result = await repository.reserveSeat(
        academyId: 'demo_academy_1',
        batchId: 'b1',
      );
      expect(result.isSuccess, isTrue);
    });

    test(
        'createAdmissionDraft creates a draft booking with calculated paise breakdown',
        () async {
      final result = await repository.createAdmissionDraft(
        academyId: 'demo_academy_1',
        academyName: 'Demo Royal Cricket Academy',
        sportName: 'Cricket',
        batchId: 'b1',
        batchName: 'Beginner Batch',
        planId: 'p1',
        planName: 'Monthly',
        basePriceInRupees: 2000.0,
      );

      expect(result.isSuccess, isTrue);
      final booking = result.dataOrNull!;
      expect(booking.status, equals(BookingStatus.draft));
      expect(booking.totalAmountInPaise, equals(240720));
    });

    test('confirmAdmission creates active Digital Membership SP-XXXXXX',
        () async {
      final draftResult = await repository.createAdmissionDraft(
        academyId: 'demo_academy_1',
        academyName: 'Demo Royal Cricket Academy',
        sportName: 'Cricket',
        batchId: 'b1',
        batchName: 'Beginner Batch',
        planId: 'p1',
        planName: 'Monthly',
        basePriceInRupees: 2000.0,
      );

      final draft = draftResult.dataOrNull!;
      final result = await repository.confirmAdmission(
        bookingId: draft.id,
        paymentId: 'pay_101',
      );

      expect(result.isSuccess, isTrue);
      final membership = result.dataOrNull!;
      expect(membership.membershipNumber, startsWith('SP-'));
      expect(membership.status, equals(MembershipStatus.active));
    });
  });
}
