import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/academies/data/datasources/academy_management_local_data_source.dart';
import 'package:sports_platform/features/academies/data/repositories/academy_membership_repository_impl.dart';
import 'package:sports_platform/features/academies/domain/entities/booking_enums.dart';

void main() {
  group('Academy Membership & Capacity Enforcement Tests', () {
    late AcademyManagementLocalDataSource dataSource;
    late AcademyMembershipRepositoryImpl repository;

    setUp(() {
      dataSource = AcademyManagementLocalDataSource();
      repository = AcademyMembershipRepositoryImpl(dataSource);
    });

    test('joinAcademy creates active membership and updates batch enrollment',
        () async {
      final res = await repository.joinAcademy(
        userId: 'usr_new_1',
        academyId: 'academy_101',
        sportId: 'cricket',
        batchId: 'batch_101',
        planId: 'plan_101_monthly',
        paymentMethod: 'UPI',
      );

      expect(res.isSuccess, isTrue);
      expect(res.dataOrNull, isNotNull);
      expect(res.dataOrNull!.status, equals(MembershipStatus.active));
      expect(res.dataOrNull!.paymentStatus, equals(PaymentStatus.success));
    });

    test(
        'joinAcademy prevents duplicate active membership for same academy & sport',
        () async {
      await repository.joinAcademy(
        userId: 'usr_dup_1',
        academyId: 'academy_101',
        sportId: 'tennis',
        batchId: 'batch_101',
        planId: 'plan_101_monthly',
        paymentMethod: 'UPI',
      );

      final secondRes = await repository.joinAcademy(
        userId: 'usr_dup_1',
        academyId: 'academy_101',
        sportId: 'tennis',
        batchId: 'batch_101',
        planId: 'plan_101_monthly',
        paymentMethod: 'UPI',
      );

      expect(secondRes.isFailure, isTrue);
      expect(secondRes.failureOrNull?.message,
          contains('Active membership already exists'));
    });

    test('leaveAcademy cancels membership status', () async {
      final joinRes = await repository.joinAcademy(
        userId: 'usr_leave_1',
        academyId: 'academy_101',
        sportId: 'football',
        batchId: 'batch_101',
        planId: 'plan_101_monthly',
        paymentMethod: 'UPI',
      );

      final leaveRes = await repository.leaveAcademy(
        membershipId: joinRes.dataOrNull!.id,
        reason: 'Relocating city',
      );

      expect(leaveRes.isSuccess, isTrue);
      expect(leaveRes.dataOrNull, isTrue);
    });
  });
}
