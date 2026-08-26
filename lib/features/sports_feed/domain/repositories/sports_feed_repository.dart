import '../entities/sports_feed_item.dart';

abstract class SportsFeedRepository {
  Future<List<SportsFeedItem>> getSportsFeed({
    required String userId,
    String? sportId,
    String? location,
    int page = 1,
    int pageSize = 20,
  });

  Future<List<SportsFeedItem>> refreshSportsFeed(String userId);
}
