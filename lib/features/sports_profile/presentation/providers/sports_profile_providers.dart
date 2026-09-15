import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../../recommendations/data/datasources/sports_profile_local_data_source.dart';
import '../../../recommendations/data/repositories/sports_profile_repository_impl.dart';
import '../../domain/entities/achievement.dart';
import '../../domain/entities/profile_visibility_settings.dart';
import '../../domain/entities/sports_interest_profile.dart';
import '../../domain/entities/sports_stats.dart';

import '../../../../core/providers/core_providers.dart';
import '../../../recommendations/data/datasources/sports_profile_remote_data_source.dart';

final sportsProfileLocalDataSourceProvider =
    Provider<SportsProfileLocalDataSource>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return SportsProfileRemoteDataSourceImpl(apiClient);
});

final sportsProfileRepositoryProvider =
    Provider<SportsProfileRepository>((ref) {
  final dataSource = ref.watch(sportsProfileLocalDataSourceProvider);
  return SportsProfileRepositoryImpl(dataSource: dataSource);
});

final sportsProfileProvider =
    FutureProvider.family<SportsInterestProfile, String>((ref, userId) async {
  final repo = ref.watch(sportsProfileRepositoryProvider);
  return repo.getProfile(userId);
});

final currentSportsProfileProvider =
    FutureProvider<SportsInterestProfile>((ref) async {
  final user = ref.watch(currentUserProvider);
  final userId = user?.id ?? 'user_a';
  final repo = ref.watch(sportsProfileRepositoryProvider);
  return repo.getProfile(userId);
});

final profileVisibilitySettingsProvider =
    FutureProvider.family<ProfileVisibilitySettings, String>(
        (ref, userId) async {
  final repo = ref.watch(sportsProfileRepositoryProvider);
  return repo.getVisibilitySettings(userId);
});

final userCustomAchievementsProvider = StateProvider<List<Achievement>>((ref) => []);

final customSportStatsProvider = StateProvider<Map<String, Map<String, String>>>((ref) => {});

final achievementsProvider =
    FutureProvider.family<List<Achievement>, String>((ref, userId) async {
  final repo = ref.watch(sportsProfileRepositoryProvider);
  final list = await repo.getAchievements(userId);
  final claimedSet = ref.watch(claimedAchievementsStoreProvider);
  final customList = ref.watch(userCustomAchievementsProvider);

  final combined = [...customList, ...list];

  if (claimedSet.isEmpty) return combined;

  return combined.map((a) {
    if (claimedSet.contains(a.id)) {
      return a.copyWith(isClaimed: true, claimedAt: DateTime.now());
    }
    return a;
  }).toList();
});

final achievementSportFilterProvider = StateProvider<String>((ref) => 'all');
final achievementRarityFilterProvider =
    StateProvider<AchievementRarity?>((ref) => null);
final claimedAchievementsStoreProvider = StateProvider<Set<String>>((ref) => {});

final sportsStatsProvider =
    FutureProvider.family<SportsStats, String>((ref, userId) async {
  final repo = ref.watch(sportsProfileRepositoryProvider);
  return repo.getSportsStats(userId);
});
