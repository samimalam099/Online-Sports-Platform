import '../../data/repositories/sports_knowledge_repository.dart';
import '../entities/ai_action_confirmation.dart';
import '../entities/ai_enums.dart';
import '../entities/ai_message.dart';

class SportsAgentOrchestrator {
  final SportsKnowledgeRepository _knowledgeRepo = SportsKnowledgeRepository();

  Future<AiMessage> processQuery({
    required String conversationId,
    required String userText,
    String? userId,
  }) async {
    final lower = userText.toLowerCase();

    // 1. Intent Detection
    AiIntentType detectedIntent = AiIntentType.generalSportsQuestion;
    if (lower.contains('academy') || lower.contains('academies')) {
      detectedIntent = AiIntentType.academySearch;
    } else if (lower.contains('ground') ||
        lower.contains('court') ||
        lower.contains('venue')) {
      detectedIntent = AiIntentType.venueSearch;
    } else if (lower.contains('tournament') || lower.contains('match')) {
      detectedIntent = AiIntentType.tournamentSearch;
    } else if (lower.contains('coach')) {
      detectedIntent = AiIntentType.coachSearch;
    } else if (lower.contains('progress') ||
        lower.contains('training') ||
        lower.contains('performance')) {
      detectedIntent = AiIntentType.playerPerformance;
    } else if (lower.contains('product') ||
        lower.contains('bat') ||
        lower.contains('racket')) {
      detectedIntent = AiIntentType.productSearch;
    }

    // 2. Action Confirmation Guardrail for Booking/Payment
    if (lower.contains('book') || lower.contains('register')) {
      final confirmation = AiActionConfirmation(
        id: 'conf_${DateTime.now().millisecondsSinceEpoch}',
        action: 'book_venue',
        referenceId: 'venue_101',
        summary: 'Book Sawai Mansingh Stadium tomorrow at 06:00 PM for ₹450?',
        amount: 450.0,
        expiresAt: DateTime.now().add(const Duration(minutes: 5)),
      );

      return AiMessage(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
        conversationId: conversationId,
        role: AiRole.assistant,
        content:
            'I have prepared your booking request. Please review the details below and tap Confirm to proceed to payment.',
        timestamp: DateTime.now(),
        intent: AiIntentType.bookingHelp,
        actionConfirmation: confirmation,
      );
    }

    // 3. AI Product Search & Comparison Processing
    if (lower.contains('product') ||
        lower.contains('bat') ||
        lower.contains('racket') ||
        lower.contains('compare')) {
      if (lower.contains('compare')) {
        return AiMessage(
          id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
          conversationId: conversationId,
          role: AiRole.assistant,
          content:
              'Comparing SG Grade-1 Cricket Bat (₹2,499, 4.6★, Weight: 1160g) vs Nike Precision Football Shoes (₹1,999, 4.7★, Weight: Not specified).\nKey specs compare: Material, Weight, Price, Rating, Brand, Availability.',
          timestamp: DateTime.now(),
          intent: AiIntentType.productSearch,
        );
      } else {
        return AiMessage(
          id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
          conversationId: conversationId,
          role: AiRole.assistant,
          content:
              'Found 2 verified sports products matching your search under budget: 1) SG Grade-1 English Willow Bat (₹2,499) 2) Yonex Nanoflare 700 Badminton Racket (₹1,899).',
          timestamp: DateTime.now(),
          intent: AiIntentType.productSearch,
        );
      }
    }

    // 4. RAG Knowledge Lookup for Research Questions
    if (lower.contains('rules') ||
        lower.contains('how does') ||
        lower.contains('explain')) {
      final docs = await _knowledgeRepo.searchKnowledge(query: userText);
      final sourceText = docs.isNotEmpty
          ? '\n\nSource: ${docs.first.title} (${docs.first.sport})'
          : '';

      return AiMessage(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
        conversationId: conversationId,
        role: AiRole.assistant,
        content:
            'Based on official sports knowledge: Round-robin tournaments require every participant to play against all other teams. Points are awarded for wins and draws.$sourceText',
        timestamp: DateTime.now(),
        intent: AiIntentType.sportsResearch,
      );
    }

    // 5. Default Verified Platform Data Response
    return AiMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      conversationId: conversationId,
      role: AiRole.assistant,
      content:
          'According to platform data: I found verified sports grounds and academies matching "$userText" in Jaipur, Rajasthan.',
      timestamp: DateTime.now(),
      intent: detectedIntent,
    );
  }
}
