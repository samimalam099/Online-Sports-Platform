import '../../domain/entities/sports_feed_item.dart';
import '../../domain/repositories/sports_feed_repository.dart';

class SportsFeedRepositoryImpl implements SportsFeedRepository {
  final List<SportsFeedItem> _feedItems = [];

  SportsFeedRepositoryImpl() {
    _seedFeed();
  }

  void _seedFeed() {
    final now = DateTime.now();

    _feedItems.addAll([
      SportsFeedItem(
        id: 'feed_1',
        type: 'match',
        sportId: 'cricket',
        title: '🏏 Demo Warriors vs Demo Strikers',
        description:
            'T20 Championship Semi-Final live match underway in Bengaluru.',
        image: 'assets/images/cricket_banner.jpg',
        entityId: 'match_1',
        entityType: 'match',
        location: 'Bengaluru, India',
        priority: 10,
        publishedAt: now.subtract(const Duration(minutes: 30)),
        deepLink: 'sports://match/match_1',
      ),
      SportsFeedItem(
        id: 'feed_2',
        type: 'tournament',
        sportId: 'badminton',
        title: '🏆 Premier Badminton Super League 2026',
        description:
            '3 badminton tournaments opening registration near Bengaluru this weekend.',
        image: 'assets/images/badminton_banner.jpg',
        entityId: 'tourn_1',
        entityType: 'tournament',
        location: 'Bengaluru, India',
        priority: 8,
        publishedAt: now.subtract(const Duration(hours: 3)),
        deepLink: 'sports://tournament/tourn_1',
      ),
      SportsFeedItem(
        id: 'feed_3',
        type: 'coach',
        sportId: 'tennis',
        title: '🎾 Advanced Serve Masterclass with Coach Alex',
        description:
            'Exclusive private coaching slots opened for weekend training sessions.',
        image: 'assets/images/coach_banner.jpg',
        entityId: 'coach_1',
        entityType: 'coach',
        location: 'Indiranagar, Bengaluru',
        priority: 6,
        publishedAt: now.subtract(const Duration(hours: 6)),
        deepLink: 'sports://coach-booking/coach_1',
      ),
      SportsFeedItem(
        id: 'feed_4',
        type: 'academy',
        sportId: 'football',
        title: '⚽ Apex Football Academy Admissions Open',
        description: 'Youth development admissions starting for U-16 players.',
        image: 'assets/images/football_banner.jpg',
        entityId: 'acad_1',
        entityType: 'academy',
        location: 'Koramangala, Bengaluru',
        priority: 5,
        publishedAt: now.subtract(const Duration(days: 1)),
        deepLink: 'sports://academy/acad_1',
      ),
    ]);
  }

  @override
  Future<List<SportsFeedItem>> getSportsFeed({
    required String userId,
    String? sportId,
    String? location,
    int page = 1,
    int pageSize = 20,
  }) async {
    var result = List<SportsFeedItem>.from(_feedItems);
    if (sportId != null) {
      result = result.where((f) => f.sportId == sportId).toList();
    }
    result.sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
    return result;
  }

  @override
  Future<List<SportsFeedItem>> refreshSportsFeed(String userId) async {
    return getSportsFeed(userId: userId);
  }
}
