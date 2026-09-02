import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/recommendations/data/datasources/sports_profile_local_data_source.dart';
import 'package:sports_platform/features/recommendations/data/repositories/sports_profile_repository_impl.dart';
import 'package:sports_platform/features/sports_profile/domain/entities/profile_visibility_settings.dart';
import 'package:sports_platform/features/sports_profile/domain/entities/skill_level.dart';

void main() {
  late SportsProfileRepository repository;

  setUp(() {
    repository = SportsProfileRepositoryImpl(
      dataSource: SportsProfileLocalDataSourceImpl(),
    );
  });

  group('Phase 31 Sports Profile Tests', () {
    test('Fetches default or existing SportsInterestProfile for User A',
        () async {
      final profile = await repository.getProfile('user_a');

      expect(profile.userId, equals('user_a'));
      expect(profile.primarySports, contains('Cricket'));
      expect(profile.skillLevels['Cricket'], equals(SkillLevel.intermediate));
    });

    test('Updates SportsInterestProfile successfully', () async {
      final profile = await repository.getProfile('user_a');
      final updated = profile.copyWith(primarySports: ['Football', 'Cricket']);

      await repository.updateProfile(updated);

      final fetched = await repository.getProfile('user_a');
      expect(fetched.primarySports.first, equals('Football'));
    });

    test('Manages ProfileVisibilitySettings correctly', () async {
      final settings = await repository.getVisibilitySettings('user_a');
      expect(settings.profileVisibility, equals(VisibilityLevel.public));

      final updated = settings.copyWith(activityVisibility: true);
      await repository.updateVisibilitySettings('user_a', updated);

      final fetched = await repository.getVisibilitySettings('user_a');
      expect(fetched.activityVisibility, isTrue);
    });

    test('Calculates SportsStats win rate percentage accurately', () async {
      final stats = await repository.getSportsStats('user_a');

      expect(stats.matchesPlayed, equals(14));
      expect(stats.wins, equals(10));
      expect(stats.winRatePercent, equals(71.0));
    });

    test('Fetches achievements correctly', () async {
      final achs = await repository.getAchievements('user_a');
      expect(achs, isNotEmpty);
      expect(achs.first.title, isNotEmpty);
    });
  });
}
