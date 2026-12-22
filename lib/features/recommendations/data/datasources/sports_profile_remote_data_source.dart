import '../../../../core/network/api_client.dart';
import '../../../sports_profile/domain/entities/achievement.dart';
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
import 'sports_profile_local_data_source.dart';

class SportsProfileRemoteDataSourceImpl
    implements SportsProfileLocalDataSource {
  final ApiClient _apiClient;
  final SportsProfileLocalDataSource _fallbackLocalDS =
      SportsProfileLocalDataSourceImpl();

  SportsProfileRemoteDataSourceImpl(this._apiClient);

  @override
  Future<SportsInterestProfile> getProfile(String userId) async {
    if (userId.isEmpty || userId == 'user_a') {
      return _fallbackLocalDS.getProfile(userId);
    }
    try {
      final response = await _apiClient.get('/players/$userId');
      if (response.data != null && response.data['data'] != null) {
        final data = response.data['data'];
        final String prefSport = (data['preferredSport'] ?? '').toString().trim();
        final String exp = (data['experience'] ?? 'Beginner').toString();

        SkillLevel skill = SkillLevel.beginner;
        if (exp.toLowerCase().contains('inter')) {
          skill = SkillLevel.intermediate;
        } else if (exp.toLowerCase().contains('adv') || exp.toLowerCase().contains('pro')) {
          skill = SkillLevel.advanced;
        }

        return SportsInterestProfile(
          id: data['id'] ?? 'prof_$userId',
          userId: userId,
          primarySports: prefSport.isNotEmpty ? [prefSport] : const [],
          secondarySports: const [],
          skillLevels: prefSport.isNotEmpty ? {prefSport: skill} : const {},
          sportInterests: prefSport.isNotEmpty
              ? [
                  SportInterest(
                    sportId: prefSport.toLowerCase(),
                    sportName: prefSport,
                    interestScore: 80.0,
                    skillLevel: skill,
                    priority: 1,
                    lastActiveAt: DateTime.now(),
                  )
                ]
              : const [],
          preferredActivities: const ['Grounds', 'Academies'],
          preferredGameTypes: const [],
          preferredPlayingTimes: const [PreferredPlayingTime.evening],
          preferredDays: const [PreferredDay.saturday, PreferredDay.sunday],
          locationPreference: const LocationPreference(),
          pricePreference: PricePreference.noPreference,
          goals: const [SportsGoal.fitness],
          lastUpdatedAt: DateTime.now(),
        );
      }
    } catch (_) {
      // Fallback if offline
    }
    return _fallbackLocalDS.getProfile(userId);
  }

  @override
  Future<void> saveProfile(SportsInterestProfile profile) async {
    await _fallbackLocalDS.saveProfile(profile);
  }

  @override
  Future<ProfileVisibilitySettings> getVisibilitySettings(String userId) async {
    return _fallbackLocalDS.getVisibilitySettings(userId);
  }

  @override
  Future<void> saveVisibilitySettings(
      String userId, ProfileVisibilitySettings settings) async {
    await _fallbackLocalDS.saveVisibilitySettings(userId, settings);
  }

  @override
  Future<List<Achievement>> getAchievements(String userId) async {
    if (userId.isEmpty || userId == 'user_a') {
      return const [];
    }
    try {
      final response = await _apiClient.get('/players/$userId');
      if (response.data != null && response.data['data'] != null) {
        final List? achievementsJson = response.data['data']['achievements'];
        if (achievementsJson != null && achievementsJson.isNotEmpty) {
          final List<Achievement> result = [];
          for (var item in achievementsJson) {
            final ach = item['achievement'];
            if (ach != null) {
              result.add(
                Achievement(
                  id: ach['id'] ?? 'ach_${DateTime.now().millisecondsSinceEpoch}',
                  userId: userId,
                  title: ach['title'] ?? 'Player Achievement',
                  description: ach['description'] ?? 'Earned via verified play',
                  iconName: ach['icon'] ?? 'emoji_events',
                  rarity: AchievementRarity.rare,
                  category: AchievementCategory.participation,
                  verificationStatus: VerificationStatus.verified,
                  sportId: ach['sport']?['slug'] ?? 'cricket',
                  sportName: ach['sport']?['name'] ?? 'Cricket',
                  earnedAt: DateTime.now(),
                  uniqueReferenceId: item['id'] ?? 'PX-CR-001',
                ),
              );
            }
          }
          return result;
        }
        // If user has 0 achievements in database
        return const [];
      }
    } catch (_) {
      // Fallback
    }
    return const [];
  }

  @override
  Future<SportsStats> getSportsStats(String userId) async {
    if (userId.isEmpty || userId == 'user_a') {
      return _fallbackLocalDS.getSportsStats(userId);
    }
    try {
      final response = await _apiClient.get('/players/$userId');
      if (response.data != null && response.data['data'] != null) {
        final List? statsJson = response.data['data']['statistics'];
        if (statsJson != null && statsJson.isNotEmpty) {
          int matches = 0;
          int wins = 0;
          int tournaments = 0;
          double hours = 0.0;

          for (var s in statsJson) {
            matches += (s['matchesPlayed'] as num? ?? 0).toInt();
            wins += (s['wins'] as num? ?? 0).toInt();
            tournaments += (s['tournamentsPlayed'] as num? ?? 0).toInt();
            hours += (s['hoursPlayed'] as num? ?? 0.0).toDouble();
          }

          return SportsStats(
            userId: userId,
            matchesPlayed: matches,
            wins: wins,
            trainingSessionsCount: 0,
            tournamentsCount: tournaments,
            videoAnalysesCount: 0,
            hoursPlayed: hours,
          );
        }
        // Return 0 stats for fresh database user
        return SportsStats(
          userId: userId,
          matchesPlayed: 0,
          wins: 0,
          trainingSessionsCount: 0,
          tournamentsCount: 0,
          videoAnalysesCount: 0,
          hoursPlayed: 0.0,
        );
      }
    } catch (_) {
      // Fallback
    }
    return SportsStats(
      userId: userId,
      matchesPlayed: 0,
      wins: 0,
      trainingSessionsCount: 0,
      tournamentsCount: 0,
      videoAnalysesCount: 0,
      hoursPlayed: 0.0,
    );
  }
}
