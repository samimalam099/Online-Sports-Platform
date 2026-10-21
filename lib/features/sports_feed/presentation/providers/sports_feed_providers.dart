import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/follow_repository_impl.dart';
import '../../data/repositories/sports_feed_repository_impl.dart';
import '../../data/repositories/sports_news_repository_impl.dart';
import '../../domain/entities/follow_entity.dart';
import '../../domain/entities/sports_feed_item.dart';
import '../../domain/entities/sports_news_item.dart';
import '../../domain/repositories/follow_repository.dart';
import '../../domain/repositories/sports_feed_repository.dart';
import '../../../../core/providers/core_providers.dart';
import '../../domain/repositories/sports_news_repository.dart';

// Infrastructure Providers
final sportsFeedRepositoryProvider = Provider<SportsFeedRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return SportsFeedRepositoryImpl(apiClient);
});

final sportsNewsRepositoryProvider = Provider<SportsNewsRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return SportsNewsRepositoryImpl(apiClient);
});

final followRepositoryProvider = Provider<FollowRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return FollowRepositoryImpl(apiClient);
});

// Sports Feed Provider
final sportsFeedProvider =
    FutureProvider.family<List<SportsFeedItem>, String?>((ref, sportId) async {
  final repo = ref.watch(sportsFeedRepositoryProvider);
  return repo.getSportsFeed(userId: 'current_user', sportId: sportId);
});

// Sports News Provider
final sportsNewsProvider =
    FutureProvider.family<List<SportsNewsItem>, String?>((ref, sportId) async {
  final repo = ref.watch(sportsNewsRepositoryProvider);
  return repo.getLatestNews(sportId: sportId);
});

// Follow System Notifier
class FollowNotifier extends StateNotifier<AsyncValue<List<FollowEntity>>> {
  final FollowRepository _repository;
  final String _userId = 'current_user';

  FollowNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadFollows();
  }

  Future<void> loadFollows() async {
    try {
      state = const AsyncValue.loading();
      final list = await _repository.getFollowedEntities(_userId);
      state = AsyncValue.data(list);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> toggleFollow({
    required String entityType,
    required String entityId,
  }) async {
    try {
      final isFav = await _repository.isFollowing(
        userId: _userId,
        entityType: entityType,
        entityId: entityId,
      );

      if (isFav) {
        await _repository.unfollow(
          userId: _userId,
          entityType: entityType,
          entityId: entityId,
        );
      } else {
        await _repository.follow(
          userId: _userId,
          entityType: entityType,
          entityId: entityId,
        );
      }
      await loadFollows();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final followNotifierProvider =
    StateNotifierProvider<FollowNotifier, AsyncValue<List<FollowEntity>>>(
        (ref) {
  final repo = ref.watch(followRepositoryProvider);
  return FollowNotifier(repo);
});
