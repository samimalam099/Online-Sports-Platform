import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/ai_assistant/domain/entities/ai_enums.dart';
import 'package:sports_platform/features/ai_assistant/domain/services/sports_agent_orchestrator.dart';

void main() {
  group('AI Action Confirmation Guardrail Tests', () {
    late SportsAgentOrchestrator orchestrator;

    setUp(() {
      orchestrator = SportsAgentOrchestrator();
    });

    test('Booking requests return AiActionConfirmation and require user tap',
        () async {
      final msg = await orchestrator.processQuery(
        conversationId: 'conv_101',
        userText: 'Book Sawai Mansingh Stadium tomorrow 6 PM',
      );

      expect(msg.intent, equals(AiIntentType.bookingHelp));
      expect(msg.actionConfirmation, isNotNull);
      expect(msg.actionConfirmation!.isPending, isTrue);
      expect(msg.actionConfirmation!.amount, equals(450.0));
    });
  });
}
