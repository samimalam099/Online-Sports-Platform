import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sports_platform/core/storage/storage_service.dart';
import 'package:sports_platform/features/sports/presentation/providers/recent_searches_provider.dart';

void main() {
  late StorageService storageService;
  late RecentSearchesNotifier notifier;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    storageService = await StorageService.init();
    notifier = RecentSearchesNotifier(storageService);
  });

  group('RecentSearchesNotifier Tests', () {
    test('adds search and maintains most recent order', () async {
      await notifier.addSearch('Cricket');
      await notifier.addSearch('Football');
      expect(notifier.state, equals(['Football', 'Cricket']));
    });

    test('deduplicates case-insensitively', () async {
      await notifier.addSearch('Cricket');
      await notifier.addSearch('Football');
      await notifier.addSearch('cricket');
      expect(notifier.state, equals(['cricket', 'Football']));
    });

    test('caps maximum items at 10', () async {
      for (var i = 1; i <= 15; i++) {
        await notifier.addSearch('Sport $i');
      }
      expect(notifier.state.length, equals(10));
      expect(notifier.state.first, equals('Sport 15'));
    });

    test('removes search and clears all', () async {
      await notifier.addSearch('Cricket');
      await notifier.addSearch('Football');
      await notifier.removeSearch('Cricket');
      expect(notifier.state, equals(['Football']));

      await notifier.clearAll();
      expect(notifier.state, isEmpty);
    });
  });
}
