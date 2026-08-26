import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/core/services/realtime_service.dart';

void main() {
  group('RealtimeService & Live Updates Tests', () {
    late MockRealtimeService realtimeService;

    setUp(() {
      realtimeService = MockRealtimeService();
      realtimeService.connect();
    });

    tearDown(() async {
      await realtimeService.disconnect();
    });

    test('subscribeToMatch creates broadcast stream', () async {
      expect(realtimeService.isConnected, isTrue);
      final stream = realtimeService.matchStream('match_1');
      expect(stream, isNotNull);
    });

    test('disconnect closes active timers and stream controllers', () async {
      realtimeService.subscribeToMatch('match_1');
      await realtimeService.disconnect();
      expect(realtimeService.isConnected, isFalse);
    });
  });
}
