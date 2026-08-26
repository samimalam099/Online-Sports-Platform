import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/ai_assistant/domain/entities/ai_enums.dart';
import 'package:sports_platform/features/ai_assistant/domain/services/sports_agent_orchestrator.dart';

void main() {
  group('SportsAgentOrchestrator Intent & Reasoning Tests', () {
    late SportsAgentOrchestrator orchestrator;

    setUp(() {
      orchestrator = SportsAgentOrchestrator();
    });

    test('processQuery detects academySearch intent for academy query',
        () async {
      final msg = await orchestrator.processQuery(
        conversationId: 'conv_101',
        userText: 'Find badminton academies in Jaipur',
      );

      expect(msg.intent, equals(AiIntentType.academySearch));
      expect(msg.content.contains('platform data'), isTrue);
    });

    test('processQuery detects venueSearch intent for ground query', () async {
      final msg = await orchestrator.processQuery(
        conversationId: 'conv_101',
        userText: 'Find floodlit cricket grounds',
      );

      expect(msg.intent, equals(AiIntentType.venueSearch));
    });
  });
}
