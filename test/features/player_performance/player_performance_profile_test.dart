import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/player_performance/data/datasources/player_performance_local_data_source.dart';
import 'package:sports_platform/features/player_performance/domain/entities/sport_skill_definition.dart';

void main() {
  group('PlayerPerformanceProfile & SportSkillDefinition Tests', () {
    late PlayerPerformanceLocalDataSource dataSource;

    setUp(() {
      dataSource = PlayerPerformanceLocalDataSource();
    });

    test(
        'getProfile returns player performance profile with primary sport and skill level',
        () async {
      final profile = await dataSource.getProfile('usr_101');

      expect(profile.playerId, equals('usr_101'));
      expect(profile.primarySport, equals('badminton'));
      expect(profile.skillLevel, equals('intermediate'));
      expect(profile.experienceYears, equals(3));
    });

    test(
        'getStandardSkillDefinitions returns configurable skills for multiple sports',
        () {
      final skills = SportSkillDefinition.getStandardSkillDefinitions();

      expect(skills.any((s) => s.sportId == 'cricket'), isTrue);
      expect(skills.any((s) => s.sportId == 'football'), isTrue);
      expect(skills.any((s) => s.sportId == 'tennis'), isTrue);
      expect(skills.any((s) => s.sportId == 'badminton'), isTrue);
    });
  });
}
