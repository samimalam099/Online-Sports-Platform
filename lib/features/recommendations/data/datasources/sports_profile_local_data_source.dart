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

    // User A: Cricket + Intermediate + Competition + Evening
    _profileStore['user_a'] = SportsInterestProfile(
      id: 'profile_user_a',
      userId: 'user_a',
      primarySports: ['Cricket'],
      secondarySports: ['Football'],
      skillLevels: {
        'Cricket': SkillLevel.intermediate,
        'Football': SkillLevel.beginner,
      },
      sportInterests: [
        SportInterest(
          sportId: 'cricket',
          sportName: 'Cricket',
          interestScore: 92.0,
          skillLevel: SkillLevel.intermediate,
          priority: 1,
          lastActiveAt: now,
        ),
        SportInterest(
          sportId: 'football',
          sportName: 'Football',
          interestScore: 55.0,
          skillLevel: SkillLevel.beginner,
          priority: 2,
          lastActiveAt: now.subtract(const Duration(days: 3)),
        ),
      ],
      preferredActivities: ['Academies', 'Matches', 'Tournaments'],
      preferredGameTypes: ['T20', 'Limited Overs'],
      preferredPlayingTimes: [PreferredPlayingTime.evening],
      preferredDays: [PreferredDay.saturday, PreferredDay.sunday],
      locationPreference: const LocationPreference(
        mode: LocationPreferenceMode.customRadius,
        radiusKm: 10.0,
        cityName: 'Bengaluru',
      ),
      pricePreference: PricePreference.moderate,
      goals: [
        SportsGoal.compete,
        SportsGoal.joinTournaments,
        SportsGoal.bookGrounds
      ],
      lastUpdatedAt: now,
    );

    // User B: Football + Beginner + Learning + Morning
    _profileStore['user_b'] = SportsInterestProfile(
      id: 'profile_user_b',
      userId: 'user_b',
      primarySports: ['Football'],
      secondarySports: ['Badminton'],
      skillLevels: {
        'Football': SkillLevel.beginner,
        'Badminton': SkillLevel.beginner,
      },
      sportInterests: [
        SportInterest(
          sportId: 'football',
          sportName: 'Football',
          interestScore: 88.0,
          skillLevel: SkillLevel.beginner,
          priority: 1,
          lastActiveAt: now,
        ),
        SportInterest(
          sportId: 'badminton',
          sportName: 'Badminton',
          interestScore: 42.0,
          skillLevel: SkillLevel.beginner,
          priority: 2,
          lastActiveAt: now.subtract(const Duration(days: 10)),
        ),
      ],
      preferredActivities: ['Academies', 'Coaching'],
      preferredGameTypes: ['5v5 Turf'],
      preferredPlayingTimes: [PreferredPlayingTime.morning],
      preferredDays: [
        PreferredDay.saturday,
        PreferredDay.sunday,
        PreferredDay.wednesday
      ],
      locationPreference: const LocationPreference(
        mode: LocationPreferenceMode.customRadius,
        radiusKm: 15.0,
        cityName: 'Mumbai',
      ),
      pricePreference: PricePreference.budget,
      goals: [
        SportsGoal.learnSport,
        SportsGoal.findAcademy,
        SportsGoal.findCoach
      ],
      lastUpdatedAt: now,
    );

    // User C: Tennis + Advanced + Performance + Evening
    _profileStore['user_c'] = SportsInterestProfile(
      id: 'profile_user_c',
      userId: 'user_c',
      primarySports: ['Tennis'],
      secondarySports: ['Squash'],
      skillLevels: {
        'Tennis': SkillLevel.advanced,
        'Squash': SkillLevel.intermediate,
      },
      sportInterests: [
        SportInterest(
          sportId: 'tennis',
          sportName: 'Tennis',
          interestScore: 96.0,
          skillLevel: SkillLevel.advanced,
          priority: 1,
          lastActiveAt: now,
        ),
        SportInterest(
          sportId: 'squash',
          sportName: 'Squash',
          interestScore: 60.0,
          skillLevel: SkillLevel.intermediate,
          priority: 2,
          lastActiveAt: now.subtract(const Duration(days: 5)),
        ),
      ],
      preferredActivities: ['Video Analysis', 'High Performance Coaching'],
      preferredGameTypes: ['Singles Matches'],
      preferredPlayingTimes: [
        PreferredPlayingTime.evening,
        PreferredPlayingTime.night
      ],
      preferredDays: [
        PreferredDay.friday,
        PreferredDay.saturday,
        PreferredDay.sunday
      ],
      locationPreference: const LocationPreference(
        mode: LocationPreferenceMode.customRadius,
        radiusKm: 25.0,
        cityName: 'Delhi',
      ),
      pricePreference: PricePreference.premium,
      goals: [
        SportsGoal.analyzePerformance,
        SportsGoal.improveSkills,
        SportsGoal.findCoach
      ],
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
