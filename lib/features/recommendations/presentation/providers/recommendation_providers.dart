import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../data/datasources/recommendation_local_data_source.dart';
import '../../data/datasources/user_behavior_local_data_source.dart';
import '../../data/repositories/recommendation_repository_impl.dart';
import '../../domain/entities/recommendation_score.dart';
import '../../domain/services/interest_scoring_service.dart';
import '../../domain/services/recommendation_engine.dart';
import '../../../sports_profile/presentation/providers/sports_profile_providers.dart';

import '../../../../core/providers/core_providers.dart';
import '../../data/datasources/recommendation_remote_data_source.dart';

final userBehaviorDataSourceProvider =
    Provider<UserBehaviorLocalDataSource>((ref) {
  return UserBehaviorLocalDataSourceImpl();
});

final recommendationDataSourceProvider =
    Provider<RecommendationLocalDataSource>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return RecommendationRemoteDataSourceImpl(apiClient);
});

final recommendationRepositoryProvider =
    Provider<RecommendationRepositoryImpl>((ref) {
  final recDS = ref.watch(recommendationDataSourceProvider);
  final profileDS = ref.watch(sportsProfileLocalDataSourceProvider);
  final behaviorDS = ref.watch(userBehaviorDataSourceProvider);

  return RecommendationRepositoryImpl(
    recDataSource: recDS,
    profileDataSource: profileDS,
    behaviorDataSource: behaviorDS,
  );
});

final recommendationEngineProvider = Provider<RecommendationEngine>((ref) {
  return ref.watch(recommendationRepositoryProvider);
});

final interestScoringServiceProvider = Provider<InterestScoringService>((ref) {
  return ref.watch(recommendationRepositoryProvider);
});

final personalizedHomeFeedProvider =
    FutureProvider<List<RecommendationScore>>((ref) async {
  final user = ref.watch(currentUserProvider);
  final userId = user?.id ?? 'user_a';
  final engine = ref.watch(recommendationEngineProvider);
  return engine.getPersonalizedHome(userId);
});

final recommendedAcademiesProvider =
    FutureProvider<List<RecommendationScore>>((ref) async {
  final user = ref.watch(currentUserProvider);
  final userId = user?.id ?? 'user_a';
  final engine = ref.watch(recommendationEngineProvider);
  return engine.getRecommendedAcademies(userId);
});

final recommendedGroundsProvider =
    FutureProvider<List<RecommendationScore>>((ref) async {
  final user = ref.watch(currentUserProvider);
  final userId = user?.id ?? 'user_a';
  final engine = ref.watch(recommendationEngineProvider);
  return engine.getRecommendedGrounds(userId);
});

final recommendedCoachesProvider =
    FutureProvider<List<RecommendationScore>>((ref) async {
  final user = ref.watch(currentUserProvider);
  final userId = user?.id ?? 'user_a';
  final engine = ref.watch(recommendationEngineProvider);
  return engine.getRecommendedCoaches(userId);
});

final recommendedTournamentsProvider =
    FutureProvider<List<RecommendationScore>>((ref) async {
  final user = ref.watch(currentUserProvider);
  final userId = user?.id ?? 'user_a';
  final engine = ref.watch(recommendationEngineProvider);
  return engine.getRecommendedTournaments(userId);
});

final recommendedProductsProvider =
    FutureProvider<List<RecommendationScore>>((ref) async {
  final user = ref.watch(currentUserProvider);
  final userId = user?.id ?? 'user_a';
  final engine = ref.watch(recommendationEngineProvider);
  return engine.getRecommendedProducts(userId);
});
