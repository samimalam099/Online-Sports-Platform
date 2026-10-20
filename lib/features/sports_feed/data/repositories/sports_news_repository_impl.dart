import '../../domain/entities/sports_news_item.dart';
import '../../domain/repositories/sports_news_repository.dart';

class SportsNewsRepositoryImpl implements SportsNewsRepository {
  final List<SportsNewsItem> _newsItems = [];

  SportsNewsRepositoryImpl() {
    _seedNews();
  }

  void _seedNews() {
    // Clean production state
  }

  @override
  Future<List<SportsNewsItem>> getLatestNews({String? sportId}) async {
    if (sportId != null) {
      return _newsItems.where((n) => n.sportId == sportId).toList();
    }
    return _newsItems;
  }

  @override
  Future<SportsNewsItem?> getNewsDetails(String newsId) async {
    try {
      return _newsItems.firstWhere((n) => n.id == newsId);
    } catch (_) {
      return null;
    }
  }
}
