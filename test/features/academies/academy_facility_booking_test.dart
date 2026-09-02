import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/academies/data/datasources/academy_management_local_data_source.dart';
import 'package:sports_platform/features/academies/data/repositories/academy_facility_repository_impl.dart';

void main() {
  group('Academy Facility & Access Control Tests', () {
    late AcademyManagementLocalDataSource dataSource;
    late AcademyFacilityRepositoryImpl facilityRepo;

    setUp(() {
      dataSource = AcademyManagementLocalDataSource();
      facilityRepo = AcademyFacilityRepositoryImpl(dataSource);
    });

    test('getFacilitiesForAcademy retrieves public and membersOnly courts',
        () async {
      final res = await facilityRepo.getFacilitiesForAcademy('academy_101');
      expect(res.isSuccess, isTrue);
      expect(res.dataOrNull!.length, greaterThanOrEqualTo(2));
    });

    test('validateFacilityAccess grants access for member on membersOnly court',
        () async {
      final res = await facilityRepo.validateFacilityAccess(
        facilityId: 'af_1',
        userId: 'usr_101',
      );
      expect(res.isSuccess, isTrue);
      expect(res.dataOrNull, isTrue);
    });

    test(
        'validateFacilityAccess denies access for non-member on membersOnly court',
        () async {
      final res = await facilityRepo.validateFacilityAccess(
        facilityId: 'af_1',
        userId: 'usr_non_member',
      );
      expect(res.isSuccess, isTrue);
      expect(res.dataOrNull, isFalse);
    });
  });
}
