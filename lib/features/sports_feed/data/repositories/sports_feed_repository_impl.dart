import '../../../../core/network/api_client.dart';
import '../../domain/entities/sports_feed_item.dart';
import '../../domain/repositories/sports_feed_repository.dart';

class SportsFeedRepositoryImpl implements SportsFeedRepository {
  final ApiClient? _apiClient;
  final List<SportsFeedItem> _feedItems = [];

  SportsFeedRepositoryImpl([this._apiClient]) {
    if (_apiClient == null) {
      _seedFeed();
    }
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

  List<dynamic> _unwrapList(dynamic res) {
    if (res == null) return [];
    if (res is List) return res;
    if (res is Map) {
      if (res['data'] is List) return res['data'] as List;
      if (res['data'] is Map && (res['data'] as Map)['data'] is List) {
        return (res['data'] as Map)['data'] as List;
      }
    }
    return [];
  }

  @override
  Future<List<SportsFeedItem>> getSportsFeed({
    required String userId,
    String? sportId,
    String? location,
    int page = 1,
    int pageSize = 20,
  }) async {
    if (_apiClient != null) {
      final items = <SportsFeedItem>[];
      try {
        final matchesRes = await _apiClient.get('/matches', queryParameters: {
          'limit': 10,
          if (sportId != null) 'sportId': sportId,
          if (location != null) 'city': location,
        });
        final rawMatches = _unwrapList(matchesRes);
        for (final m in rawMatches.whereType<Map>()) {
          final id = m['id']?.toString() ?? '';
          final title = m['title']?.toString() ?? 'Match';
          final sId = m['sportId']?.toString() ?? 'cricket';
          final venue = m['venue']?.toString() ?? m['city']?.toString() ?? 'Sports Arena';
          final desc = m['description']?.toString() ?? 'Match scheduled at $venue';
          final schedStr = m['scheduledAt']?.toString();
          final dt = schedStr != null ? DateTime.tryParse(schedStr) ?? DateTime.now() : DateTime.now();
          items.add(SportsFeedItem(
            id: 'feed_match_$id',
            type: 'match',
            sportId: sId,
            title: '🏏 $title',
            description: desc,
            image: 'assets/images/cricket_banner.jpg',
            entityId: id,
            entityType: 'match',
            location: venue,
            priority: 10,
            publishedAt: dt,
            deepLink: 'sports://match/$id',
          ));
        }
      } catch (_) {}

      try {
        final tournsRes = await _apiClient.get('/tournaments', queryParameters: {
          'limit': 10,
          if (sportId != null) 'sportId': sportId,
          if (location != null) 'city': location,
        });
        final rawTourns = _unwrapList(tournsRes);
        for (final t in rawTourns.whereType<Map>()) {
          final id = t['id']?.toString() ?? '';
          final name = t['name']?.toString() ?? 'Tournament';
          final sId = t['sportId']?.toString() ?? 'badminton';
          final loc = t['location']?.toString() ?? t['city']?.toString() ?? 'Sports Complex';
          final desc = t['description']?.toString() ?? 'Tournament starting at $loc';
          final startStr = t['startDate']?.toString();
          final dt = startStr != null ? DateTime.tryParse(startStr) ?? DateTime.now() : DateTime.now();
          items.add(SportsFeedItem(
            id: 'feed_tourn_$id',
            type: 'tournament',
            sportId: sId,
            title: '🏆 $name',
            description: desc,
            image: 'assets/images/badminton_banner.jpg',
            entityId: id,
            entityType: 'tournament',
            location: loc,
            priority: 8,
            publishedAt: dt,
            deepLink: 'sports://tournament/$id',
          ));
        }
      } catch (_) {}

      if (items.isNotEmpty) {
        items.sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
        return items;
      }
    }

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
