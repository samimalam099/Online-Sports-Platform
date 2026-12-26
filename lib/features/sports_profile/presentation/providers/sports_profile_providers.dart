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
  final userId = user?.id ?? '';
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

final playerCodeProvider =
    FutureProvider.family<String?, String>((ref, userId) async {
  if (userId.isEmpty) return null;
  try {
    final apiClient = ref.watch(apiClientProvider);
    final res = await apiClient.get('/players/$userId');
    final data = res is Map && res['data'] is Map ? res['data'] as Map : res;
    if (data is Map) {
      final code = (data['playerCode'] ?? '').toString().trim();
      if (code.isNotEmpty) return code;
    }
  } catch (_) {}
  return null;
});

final playerPublicHistoryProvider =
    FutureProvider.autoDispose.family<Map<String, dynamic>, String>(
        (ref, playerId) async {
  final apiClient = ref.watch(apiClientProvider);
  Map<String, dynamic> profile = {};
  Map<String, dynamic> career = {};
  List<Map<String, dynamic>> matches = [];

  Map<String, dynamic> unwrapMap(dynamic res) {
    if (res is Map && res['data'] is Map) {
      return Map<String, dynamic>.from(res['data'] as Map);
    }
    if (res is Map) return Map<String, dynamic>.from(res);
    return {};
  }

  List<Map<String, dynamic>> unwrapList(dynamic res) {
    final raw = res is Map && res['data'] is List
        ? res['data'] as List
        : (res is List ? res : []);
    return raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
  }

  final results = await Future.wait([
    apiClient.get('/players/$playerId').catchError((_) => null),
    apiClient.get('/players/$playerId/career-statistics').catchError((_) => null),
    apiClient.get('/players/$playerId/match-statistics').catchError((_) => null),
  ]);

  profile = unwrapMap(results[0]);
  career = unwrapMap(results[1]);
  matches = unwrapList(results[2]);

  return {
    'profile': profile,
    'career': career,
    'matches': matches,
  };
});
