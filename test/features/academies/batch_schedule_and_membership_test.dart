import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/academies/data/datasources/academy_management_local_data_source.dart';
import 'package:sports_platform/features/academies/domain/entities/booking_enums.dart';

void main() {
  group('Batch Schedule & Membership Approval Flow Tests', () {
    late AcademyManagementLocalDataSource dataSource;

    setUp(() {
      dataSource = AcademyManagementLocalDataSource();
    });

    test(
        'getAcademyBatches and getBatchSchedules return recurring weekly slots',
        () async {
      final batches = await dataSource.getAcademyBatches('academy_101');
      expect(batches.isNotEmpty, isTrue);

      final schedules = await dataSource.getBatchSchedules('batch_101');
      expect(schedules.length, equals(3));
      expect(schedules.first.dayOfWeek, equals('Monday'));
    });

    test(
        'joinAcademy with autoApprove = false returns pendingApproval membership status',
        () async {
      final membership = await dataSource.joinAcademy(
        playerId: 'usr_202',
        academyId: 'academy_101',
        batchId: 'batch_101',
        autoApprove: false,
      );

      expect(membership.status, equals(MembershipStatus.pendingApproval));
    });

    test('joinAcademy with autoApprove = true returns active membership status',
        () async {
      final membership = await dataSource.joinAcademy(
        playerId: 'usr_303',
        academyId: 'academy_101',
        batchId: 'batch_101',
        autoApprove: true,
      );

      expect(membership.status, equals(MembershipStatus.active));
    });
  });
}
