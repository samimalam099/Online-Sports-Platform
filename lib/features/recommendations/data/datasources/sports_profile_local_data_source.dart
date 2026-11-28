import '../../../sports_profile/domain/entities/achievement.dart';
import '../../../sports_profile/domain/services/universal_achievement_engine.dart';
import '../../../sports_profile/domain/entities/location_preference.dart';
import '../../../sports_profile/domain/entities/preferred_days.dart';
import '../../../sports_profile/domain/entities/preferred_playing_time.dart';
import '../../../sports_profile/domain/entities/price_preference.dart';
import '../../../sports_profile/domain/entities/profile_visibility_settings.dart';
import '../../../sports_profile/domain/entities/skill_level.dart';
import '../../../sports_profile/domain/entities/sport_interest.dart';
import '../../../sports_profile/domain/entities/sports_goal.dart';
import '../../../sports_profile/domain/entities/sports_interest_profile.dart';
import '../../../sports_profile/domain/entities/sports_stats.dart';

abstract class SportsProfileLocalDataSource {
  Future<SportsInterestProfile> getProfile(String userId);
  Future<void> saveProfile(SportsInterestProfile profile);
  Future<ProfileVisibilitySettings> getVisibilitySettings(String userId);
  Future<void> saveVisibilitySettings(
      String userId, ProfileVisibilitySettings settings);
  Future<List<Achievement>> getAchievements(String userId);
  Future<SportsStats> getSportsStats(String userId);
}

class SportsProfileLocalDataSourceImpl implements SportsProfileLocalDataSource {
  final Map<String, SportsInterestProfile> _profileStore = {};
  final Map<String, ProfileVisibilitySettings> _visibilityStore = {};

  SportsProfileLocalDataSourceImpl() {
    _initMockProfiles();
  }

  void _initMockProfiles() {
    final now = DateTime.now();
    _profileStore['user_a'] = SportsInterestProfile(
      id: 'profile_user_a',
      userId: 'user_a',
      primarySports: ['Cricket'],
      secondarySports: [],
      skillLevels: {'Cricket': SkillLevel.intermediate},
      sportInterests: [
        SportInterest(
          sportId: 'cricket',
          sportName: 'Cricket',
          interestScore: 85.0,
          skillLevel: SkillLevel.intermediate,
          priority: 1,
          lastActiveAt: now,
        ),
      ],
      preferredActivities: ['Academies', 'Grounds'],
      preferredGameTypes: [],
      preferredPlayingTimes: [PreferredPlayingTime.evening],
      preferredDays: [PreferredDay.saturday, PreferredDay.sunday],
      locationPreference: const LocationPreference(),
      pricePreference: PricePreference.noPreference,
      goals: [SportsGoal.fitness],
      lastUpdatedAt: now,
    );

    _profileStore['user_b'] = SportsInterestProfile(
      id: 'profile_user_b',
      userId: 'user_b',
      primarySports: ['Football'],
      secondarySports: [],
      skillLevels: {'Football': SkillLevel.intermediate},
      sportInterests: [
        SportInterest(
          sportId: 'football',
          sportName: 'Football',
          interestScore: 85.0,
          skillLevel: SkillLevel.intermediate,
          priority: 1,
          lastActiveAt: now,
        ),
      ],
      preferredActivities: ['Grounds', 'Tournaments'],
      preferredGameTypes: [],
      preferredPlayingTimes: [PreferredPlayingTime.morning],
      preferredDays: [PreferredDay.saturday, PreferredDay.sunday],
      locationPreference: const LocationPreference(),
      pricePreference: PricePreference.noPreference,
      goals: [SportsGoal.playCasually],
      lastUpdatedAt: now,
    );

    _profileStore['user_c'] = SportsInterestProfile(
      id: 'profile_user_c',
      userId: 'user_c',
      primarySports: ['Tennis'],
      secondarySports: [],
      skillLevels: {'Tennis': SkillLevel.advanced},
      sportInterests: [
        SportInterest(
          sportId: 'tennis',
          sportName: 'Tennis',
          interestScore: 85.0,
          skillLevel: SkillLevel.advanced,
          priority: 1,
          lastActiveAt: now,
        ),
      ],
      preferredActivities: ['Coaches', 'Academies'],
      preferredGameTypes: [],
      preferredPlayingTimes: [PreferredPlayingTime.evening],
      preferredDays: [PreferredDay.saturday, PreferredDay.sunday],
      locationPreference: const LocationPreference(),
      pricePreference: PricePreference.noPreference,
      goals: [SportsGoal.learnSport],
      lastUpdatedAt: now,
    );
  }

  @override
  Future<SportsInterestProfile> getProfile(String userId) async {
    if (_profileStore.containsKey(userId)) {
      return _profileStore[userId]!;
    }
    // Default fallback profile for new users (Cold Start)
    final now = DateTime.now();
    final defaultProfile = SportsInterestProfile(
      id: 'profile_$userId',
      userId: userId,
      primarySports: ['Cricket'],
      secondarySports: [],
      skillLevels: {'Cricket': SkillLevel.beginner},
      sportInterests: [
        SportInterest(
          sportId: 'cricket',
          sportName: 'Cricket',
          interestScore: 50.0,
          skillLevel: SkillLevel.beginner,
          priority: 1,
          lastActiveAt: now,
        ),
      ],
      preferredActivities: ['Academies', 'Grounds'],
      preferredGameTypes: [],
      preferredPlayingTimes: [PreferredPlayingTime.evening],
      preferredDays: [PreferredDay.saturday, PreferredDay.sunday],
      locationPreference: const LocationPreference(),
      pricePreference: PricePreference.noPreference,
      goals: [SportsGoal.learnSport, SportsGoal.fitness],
      lastUpdatedAt: now,
    );
    _profileStore[userId] = defaultProfile;
    return defaultProfile;
  }

  @override
  Future<void> saveProfile(SportsInterestProfile profile) async {
    _profileStore[profile.userId] = profile;
  }

  @override
  Future<ProfileVisibilitySettings> getVisibilitySettings(String userId) async {
    return _visibilityStore[userId] ?? const ProfileVisibilitySettings();
  }

  @override
  Future<void> saveVisibilitySettings(
      String userId, ProfileVisibilitySettings settings) async {
    _visibilityStore[userId] = settings;
  }

  @override
  Future<List<Achievement>> getAchievements(String userId) async {
    return UniversalAchievementEngine.getSampleAchievements(userId);
  }

  @override
  Future<SportsStats> getSportsStats(String userId) async {
    if (userId == 'user_a') {
      return SportsStats(
        userId: userId,
        matchesPlayed: 14,
        wins: 10,
        trainingSessionsCount: 8,
        tournamentsCount: 3,
        videoAnalysesCount: 2,
        hoursPlayed: 32.5,
      );
    } else if (userId == 'user_b') {
      return SportsStats(
        userId: userId,
        matchesPlayed: 6,
        wins: 3,
        trainingSessionsCount: 15,
        tournamentsCount: 1,
        videoAnalysesCount: 1,
        hoursPlayed: 24.0,
      );
    } else {
      return SportsStats(
        userId: userId,
        matchesPlayed: 22,
        wins: 18,
        trainingSessionsCount: 20,
        tournamentsCount: 5,
        videoAnalysesCount: 8,
        hoursPlayed: 65.0,
      );
    }
  }
}
