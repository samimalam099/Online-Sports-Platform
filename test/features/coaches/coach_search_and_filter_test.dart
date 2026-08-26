import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/coaches/data/datasources/coach_local_data_source.dart';
import 'package:sports_platform/features/coaches/data/repositories/coach_repository_impl.dart';
import 'package:sports_platform/features/coaches/domain/entities/coach_enums.dart';
import 'package:sports_platform/features/coaches/domain/entities/coach_filter.dart';

void main() {
  group('CoachRepository Search & Filter Tests', () {
    late CoachLocalDataSource dataSource;
    late CoachRepositoryImpl repository;

    setUp(() {
      dataSource = CoachLocalDataSource();
      repository = CoachRepositoryImpl(dataSource);
    });

    test('getCoaches returns full list when filter is null', () async {
      final coaches = await repository.getCoaches();
      expect(coaches.length, greaterThanOrEqualTo(4));
    });

    test('getCoaches filters by searchQuery case-insensitively for name',
        () async {
      const filter = CoachFilter(searchQuery: 'rahul');
      final coaches = await repository.getCoaches(filter: filter);
      expect(coaches.length, equals(1));
      expect(coaches.first.name, equals('Rahul Sharma'));
    });

    test('getCoaches filters by Sport ID', () async {
      const filter = CoachFilter(sportId: 'cricket');
      final coaches = await repository.getCoaches(filter: filter);
      expect(coaches.every((c) => c.sports.contains('cricket')), isTrue);
    });

    test('getCoaches filters by minExperienceYears', () async {
      const filter = CoachFilter(minExperienceYears: 8);
      final coaches = await repository.getCoaches(filter: filter);
      expect(coaches.every((c) => c.experienceYears >= 8), isTrue);
    });

    test('getCoaches filters by verified status', () async {
      const filter = CoachFilter(onlyVerified: true);
      final coaches = await repository.getCoaches(filter: filter);
      expect(coaches.every((c) => c.isVerified), isTrue);
    });

    test('getCoaches sorts by Lowest Price ascending', () async {
      final coaches = await repository.getCoaches(
        sortOption: CoachSortOption.lowestPrice,
      );
      for (int i = 0; i < coaches.length - 1; i++) {
        expect(coaches[i].startingPriceInPaise,
            lessThanOrEqualTo(coaches[i + 1].startingPriceInPaise));
      }
    });

    test('getCoachById returns correct coach', () async {
      final coach = await repository.getCoachById('coach_1');
      expect(coach, isNotNull);
      expect(coach!.name, equals('Rahul Sharma'));
    });
  });
}
