import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/notifications/data/services/deep_link_service_impl.dart';

void main() {
  group('DeepLinkService Parser Tests', () {
    late DeepLinkServiceImpl deepLinkService;

    setUp(() {
      deepLinkService = DeepLinkServiceImpl();
    });

    test('parse sports://match/match_123 returns match detail route', () {
      final dest = deepLinkService.parse('sports://match/match_123');
      expect(dest, isNotNull);
      expect(dest!.routePath, equals('/match/match_123'));
    });

    test('parse sports://order/order_456 returns order detail route', () {
      final dest = deepLinkService.parse('sports://order/order_456');
      expect(dest, isNotNull);
      expect(dest!.routePath, equals('/orders/order_456'));
    });

    test('parse sports://video-analysis/sess_789 returns report route', () {
      final dest = deepLinkService.parse('sports://video-analysis/sess_789');
      expect(dest, isNotNull);
      expect(dest!.routePath, equals('/video-analysis/sess_789'));
    });
  });
}
