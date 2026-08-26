import '../entities/sports_news_item.dart';

abstract class SportsNewsRepository {
  Future<List<SportsNewsItem>> getLatestNews({String? sportId});
  Future<SportsNewsItem?> getNewsDetails(String newsId);
}
