import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/ai_assistant/domain/entities/ai_enums.dart';
import 'package:sports_platform/features/ai_assistant/domain/entities/conversation_context.dart';
import 'package:sports_platform/features/ai_assistant/domain/services/intent_detector_service.dart';

void main() {
  group('IntentDetectorService Tests', () {
    late IntentDetectorService service;

    setUp(() {
      service = IntentDetectorService();
    });

    test('detects academy search intent and extracts sport and location', () {
      final intent = service.detectIntent(
        query: 'Find cricket academies in Jaipur',
      );

      expect(intent.type, equals(AiIntentType.academySearch));
      expect(intent.sport, equals('cricket'));
      expect(intent.location, equals('jaipur'));
    });

    test('detects venue search intent with price and indoor filter', () {
      final intent = service.detectIntent(
        query: 'Show me indoor badminton courts under 500 rupees',
      );

      expect(intent.type, equals(AiIntentType.venueSearch));
      expect(intent.sport, equals('badminton'));
      expect(intent.maxPrice, equals(500.0));
      expect(intent.isIndoor, isTrue);
    });

    test('detects coach search intent with experience filter', () {
      final intent = service.detectIntent(
        query: 'Find a tennis coach with 5+ years experience',
      );

      expect(intent.type, equals(AiIntentType.coachSearch));
      expect(intent.sport, equals('tennis'));
      expect(intent.minExperienceYears, equals(5));
    });

    test('detects sports research intent for rules queries', () {
      final intent = service.detectIntent(
        query:
            'What is the difference between a tennis court and a badminton court?',
      );

      expect(intent.type, equals(AiIntentType.sportsResearch));
    });

    test('uses conversation context sport when user uses pronoun follow-up',
        () {
      final context = ConversationContext(
        conversationId: 'conv_1',
        recentSport: 'cricket',
        updatedAt: DateTime.now(),
      );

      final intent = service.detectIntent(
        query: 'Which one is cheapest?',
        context: context,
      );

      expect(intent.sport, equals('cricket'));
    });
  });
}
