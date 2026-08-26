import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/academies/data/datasources/academy_management_local_data_source.dart';

void main() {
  group('Coach Availability & Certification Verification Tests', () {
    late AcademyManagementLocalDataSource dataSource;

    setUp(() {
      dataSource = AcademyManagementLocalDataSource();
    });

    test('getCoachAvailability returns weekly available coaching time slots',
        () async {
      final avails = await dataSource.getCoachAvailability('coach_1');

      expect(avails.isNotEmpty, isTrue);
      expect(avails.first.dayOfWeek, equals('Monday'));
      expect(avails.first.startTime, equals('06:00 AM'));
    });

    test('getCoachCertifications returns verified document certifications',
        () async {
      final certs = await dataSource.getCoachCertifications('coach_1');

      expect(certs.isNotEmpty, isTrue);
      expect(certs.first.title, contains('BWF Level 2'));
      expect(certs.first.verificationStatus, equals('verified'));
    });
  });
}
