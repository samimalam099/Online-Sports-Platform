import '../../domain/entities/sports_news_item.dart';
import '../../domain/repositories/sports_news_repository.dart';

class SportsNewsRepositoryImpl implements SportsNewsRepository {
  final List<SportsNewsItem> _newsItems = [];

  SportsNewsRepositoryImpl() {
    _seedNews();
  }

  void _seedNews() {
    final now = DateTime.now();

    _newsItems.addAll([
      SportsNewsItem(
        id: 'news_1',
        title: 'National Cricket Championship Finals Announced',
        summary:
            'BCCI confirms match schedule for national T20 cup finals next month.',
        sportId: 'cricket',
        source: 'Sports Desk Official',
        publishedAt: now.subtract(const Duration(hours: 4)),
        image: 'assets/images/news_cricket.jpg',
        url: 'https://sportsnews.com/cricket-finals-2026',
      ),
      SportsNewsItem(
        id: 'news_2',
        title: 'All India Badminton Open Trials Open in Bengaluru',
        summary:
            'Top junior shuttlers gather for national squad selection trials.',
        sportId: 'badminton',
        source: 'Badminton Association Press',
        publishedAt: now.subtract(const Duration(hours: 12)),
        image: 'assets/images/news_badminton.jpg',
        url: 'https://sportsnews.com/badminton-trials-2026',
      ),
    ]);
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
