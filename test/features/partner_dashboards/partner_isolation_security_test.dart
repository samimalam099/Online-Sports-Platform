import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/partner_dashboards/data/datasources/partner_local_data_source.dart';

void main() {
  group('Partner Data Isolation Security Tests', () {
    late PartnerLocalDataSource dataSource;

    setUp(() {
      dataSource = PartnerLocalDataSource();
    });

    test('Academy A query does not leak Academy B memberships or batches',
        () async {
      final academyAMemberships =
          await dataSource.getAcademyMemberships('acad_1');
      expect(academyAMemberships.isNotEmpty, isTrue);

      final academyBMemberships =
          await dataSource.getAcademyMemberships('acad_unauthorized_99');
      expect(academyBMemberships.isEmpty, isTrue);
    });

    test('Coach A query does not leak Coach B private notes', () async {
      final coachANotes = await dataSource.getCoachSessionNotes('coach_1');
      expect(coachANotes.isNotEmpty, isTrue);

      final coachBNotes =
          await dataSource.getCoachSessionNotes('coach_unauthorized_99');
      expect(coachBNotes.isEmpty, isTrue);
    });
  });
}
