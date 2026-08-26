import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/ai_assistant/data/repositories/mock_ai_gateway.dart';
import 'package:sports_platform/features/ai_assistant/domain/entities/ai_enums.dart';

void main() {
  group('Intent Detection & Entity Extraction Tests', () {
    late MockAiGateway gateway;

    setUp(() {
      gateway = MockAiGateway();
    });

    test(
        'sendMessage extracts sport, entity, budget, and location from natural language',
        () async {
      final msg = await gateway.sendMessage(
        conversationId: 'conv_test_1',
        userText:
            'Find me a badminton academy near me under 2000 rupees in Jaipur.',
      );

      expect(msg.role, equals(AiRole.assistant));
      expect(msg.content, contains('Badminton Academies'));
      expect(msg.searchResults.isNotEmpty, isTrue);
      expect(msg.searchResults.first.type, equals(AiSearchResultType.academy));
      expect(msg.searchResults.first.title,
          contains('Apex Sports Badminton Academy'));
    });

    test('sendMessage handles product discovery queries', () async {
      final msg = await gateway.sendMessage(
        conversationId: 'conv_test_1',
        userText: 'Tennis racket suggest करो 1500 budget ke andar.',
      );

      expect(msg.content, contains('Tennis Rackets'));
      expect(
          msg.searchResults.first.title, contains('Wilson Pro Tennis Racket'));
    });
  });
}
