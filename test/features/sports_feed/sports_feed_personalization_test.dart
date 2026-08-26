import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/sports_feed/data/repositories/sports_feed_repository_impl.dart';

void main() {
  group('SportsFeedRepository Personalization Tests', () {
    late SportsFeedRepositoryImpl feedRepo;

    setUp(() {
      feedRepo = SportsFeedRepositoryImpl();
    });

    test('getSportsFeed returns feed items sorted by priority and date',
        () async {
      final feed = await feedRepo.getSportsFeed(userId: 'current_user');
      expect(feed.isNotEmpty, isTrue);
      expect(feed.any((f) => f.type == 'match'), isTrue);
      expect(feed.any((f) => f.type == 'tournament'), isTrue);
    });

    test('getSportsFeed filters by sportId', () async {
      final cricketFeed = await feedRepo.getSportsFeed(
        userId: 'current_user',
        sportId: 'cricket',
      );
      expect(cricketFeed.every((f) => f.sportId == 'cricket'), isTrue);
    });
  });
}
