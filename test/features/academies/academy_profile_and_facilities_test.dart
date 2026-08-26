import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/academies/data/datasources/academy_management_local_data_source.dart';

void main() {
  group('Academy Profile, Sports & Facilities Tests', () {
    late AcademyManagementLocalDataSource dataSource;

    setUp(() {
      dataSource = AcademyManagementLocalDataSource();
    });

    test('getAcademySports returns offered sports with skill level definitions',
        () async {
      final sports = await dataSource.getAcademySports('academy_101');

      expect(sports.isNotEmpty, isTrue);
      expect(sports.any((s) => s.sportId == 'badminton'), isTrue);
      expect(sports.first.skillLevels, contains('beginner'));
    });

    test('getAcademyFacilities returns facilities and availability details',
        () async {
      final facilities = await dataSource.getAcademyFacilities('academy_101');

      expect(facilities.length, equals(2));
      expect(facilities.first.name, contains('Wooden Courts'));
      expect(facilities.first.available, isTrue);
    });

    test('getAcademyFeePlans returns recurring pricing options', () async {
      final plans = await dataSource.getAcademyFeePlans('academy_101');

      expect(plans.isNotEmpty, isTrue);
      expect(plans.first.amount, equals(2500.0));
    });
  });
}
