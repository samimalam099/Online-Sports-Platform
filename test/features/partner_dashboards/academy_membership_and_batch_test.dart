import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/partner_dashboards/academy/domain/entities/academy_membership.dart';
import 'package:sports_platform/features/partner_dashboards/academy/domain/entities/batch.dart';
import 'package:sports_platform/features/partner_dashboards/data/datasources/partner_local_data_source.dart';

void main() {
  group('Academy Membership & Batch Capacity Tests', () {
    late PartnerLocalDataSource dataSource;

    setUp(() {
      dataSource = PartnerLocalDataSource();
    });

    test('getAcademyMemberships returns memberships and supports approval',
        () async {
      final list = await dataSource.getAcademyMemberships('acad_1');
      expect(list.isNotEmpty, isTrue);

      final approved = await dataSource.approveMembership(list.first.id);
      expect(approved.status, equals(MembershipStatus.active));
    });

    test('batch capacity enforcement detects full batches', () async {
      final batches = await dataSource.getAcademyBatches('acad_1');
      final fullBatches = batches.where((b) => b.isFull).toList();
      expect(fullBatches.isNotEmpty, isTrue);
      expect(fullBatches.first.status, equals(BatchStatus.full));
      expect(fullBatches.first.currentEnrollment >= fullBatches.first.capacity,
          isTrue);
    });
  });
}
