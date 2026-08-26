import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sports_platform/core/storage/storage_service.dart';
import 'package:sports_platform/features/academies/presentation/providers/favorite_academies_provider.dart';

void main() {
  late StorageService storageService;
  late FavoriteAcademyNotifier notifier;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    storageService = await StorageService.init();
    notifier = FavoriteAcademyNotifier(storageService);
  });

  group('FavoriteAcademyNotifier Tests', () {
    test('toggles favorite academy ID on and off', () async {
      expect(notifier.isFavorite('demo_1'), isFalse);

      await notifier.toggleFavorite('demo_1');
      expect(notifier.isFavorite('demo_1'), isTrue);
      expect(notifier.state, contains('demo_1'));

      await notifier.toggleFavorite('demo_1');
      expect(notifier.isFavorite('demo_1'), isFalse);
      expect(notifier.state, isNot(contains('demo_1')));
    });
  });
}
