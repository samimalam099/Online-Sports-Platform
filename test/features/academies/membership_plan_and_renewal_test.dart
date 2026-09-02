import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/academies/data/datasources/academy_management_local_data_source.dart';
import 'package:sports_platform/features/academies/data/repositories/academy_membership_repository_impl.dart';
import 'package:sports_platform/features/academies/data/repositories/membership_plan_repository_impl.dart';

void main() {
  group('Membership Plan & Renewal Tests', () {
    late AcademyManagementLocalDataSource dataSource;
    late MembershipPlanRepositoryImpl planRepo;
    late AcademyMembershipRepositoryImpl membershipRepo;

    setUp(() {
      dataSource = AcademyManagementLocalDataSource();
      planRepo = MembershipPlanRepositoryImpl(dataSource);
      membershipRepo = AcademyMembershipRepositoryImpl(dataSource);
    });

    test('getPlansForAcademy returns monthly and quarterly plans with benefits',
        () async {
      final res = await planRepo.getPlansForAcademy('academy_101');
      expect(res.isSuccess, isTrue);
      expect(res.dataOrNull!.length, greaterThanOrEqualTo(2));
      expect(res.dataOrNull!.first.benefits.isNotEmpty, isTrue);
    });

    test('renewMembership extends membership end date', () async {
      final renewRes = await membershipRepo.renewMembership(
        membershipId: 'mem_101',
        planId: 'plan_101_monthly',
        paymentMethod: 'UPI',
      );

      expect(renewRes.isSuccess, isTrue);
      expect(renewRes.dataOrNull!.endDate.isAfter(DateTime.now()), isTrue);
    });
  });
}
