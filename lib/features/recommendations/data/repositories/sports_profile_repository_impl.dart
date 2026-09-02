import '../../../sports_profile/domain/entities/achievement.dart';
import '../../../sports_profile/domain/entities/profile_visibility_settings.dart';
import '../../../sports_profile/domain/entities/sports_interest_profile.dart';
import '../../../sports_profile/domain/entities/sports_stats.dart';
import '../datasources/sports_profile_local_data_source.dart';

abstract class SportsProfileRepository {
  Future<SportsInterestProfile> getProfile(String userId);
  Future<void> updateProfile(SportsInterestProfile profile);
  Future<ProfileVisibilitySettings> getVisibilitySettings(String userId);
  Future<void> updateVisibilitySettings(
      String userId, ProfileVisibilitySettings settings);
  Future<List<Achievement>> getAchievements(String userId);
  Future<SportsStats> getSportsStats(String userId);
}

class SportsProfileRepositoryImpl implements SportsProfileRepository {
  final SportsProfileLocalDataSource dataSource;

  SportsProfileRepositoryImpl({required this.dataSource});

  @override
  Future<SportsInterestProfile> getProfile(String userId) {
    return dataSource.getProfile(userId);
  }

  @override
  Future<void> updateProfile(SportsInterestProfile profile) {
    return dataSource.saveProfile(profile);
  }

  @override
  Future<ProfileVisibilitySettings> getVisibilitySettings(String userId) {
    return dataSource.getVisibilitySettings(userId);
  }

  @override
  Future<void> updateVisibilitySettings(
      String userId, ProfileVisibilitySettings settings) {
    return dataSource.saveVisibilitySettings(userId, settings);
  }

  @override
  Future<List<Achievement>> getAchievements(String userId) {
    return dataSource.getAchievements(userId);
  }

  @override
  Future<SportsStats> getSportsStats(String userId) {
    return dataSource.getSportsStats(userId);
  }
}
