import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/ai_assistant/domain/entities/ai_enums.dart';
import 'package:sports_platform/features/ai_assistant/domain/services/sports_agent_orchestrator.dart';

void main() {
  group('RAG & Sports Research Knowledge Tests', () {
    late SportsAgentOrchestrator orchestrator;

    setUp(() {
      orchestrator = SportsAgentOrchestrator();
    });

    test(
        'processQuery attaches citation source metadata for research questions',
        () async {
      final msg = await orchestrator.processQuery(
        conversationId: 'conv_101',
        userText:
            'How does round-robin tournament work and what are the rules?',
      );

      expect(msg.intent, equals(AiIntentType.sportsResearch));
      expect(msg.content.contains('Source:'), isTrue);
    });
  });
}
