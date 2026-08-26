import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/sports_feed/data/repositories/sports_news_repository_impl.dart';

void main() {
  group('SportsNewsRepository Tests', () {
    late SportsNewsRepositoryImpl newsRepo;

    setUp(() {
      newsRepo = SportsNewsRepositoryImpl();
    });

    test('getLatestNews returns sports news items with source citations',
        () async {
      final news = await newsRepo.getLatestNews();
      expect(news.isNotEmpty, isTrue);
      expect(news.first.source.isNotEmpty, isTrue);
      expect(news.first.url, contains('https://'));
    });
  });
}
