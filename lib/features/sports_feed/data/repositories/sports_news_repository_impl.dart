import '../../../../core/network/api_client.dart';
import '../../domain/entities/sports_news_item.dart';
import '../../domain/repositories/sports_news_repository.dart';

class SportsNewsRepositoryImpl implements SportsNewsRepository {
  final ApiClient? _apiClient;
  final List<SportsNewsItem> _newsItems = [];

  SportsNewsRepositoryImpl([this._apiClient]);

  @override
  Future<List<SportsNewsItem>> getLatestNews({String? sportId}) async {
    if (_apiClient != null) {
      try {
        final res = await _apiClient.get(
          '/sports/news',
          queryParameters: sportId != null ? {'sportId': sportId} : null,
        );
        final raw = res is Map && res['data'] is List
            ? res['data'] as List
            : (res is List ? res : []);
        if (raw.isNotEmpty) {
          final items = raw.map((item) {
            final m = Map<String, dynamic>.from(item as Map);
            return SportsNewsItem(
              id: (m['id'] ?? '').toString(),
              title: (m['title'] ?? '').toString(),
              summary: (m['summary'] ?? '').toString(),
              sportId: (m['sportId'] ?? 'general').toString(),
              source: (m['source'] ?? 'Playxera Sports Desk').toString(),
              publishedAt: DateTime.tryParse(m['publishedAt']?.toString() ?? '') ??
                  DateTime.now(),
              image: m['image']?.toString(),
              url: m['url']?.toString(),
            );
          }).toList();
          return items;
        }
      } catch (_) {}
    }

    if (sportId != null) {
      return _newsItems.where((n) => n.sportId == sportId).toList();
    }
    return _newsItems;
  }

  @override
  Future<SportsNewsItem?> getNewsDetails(String newsId) async {
    final all = await getLatestNews();
    try {
      return all.firstWhere((n) => n.id == newsId);
    } catch (_) {
      return null;
    }
  }
}
