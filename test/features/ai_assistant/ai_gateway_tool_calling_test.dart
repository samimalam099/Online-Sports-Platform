import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/academies/data/datasources/academy_local_data_source.dart';
import 'package:sports_platform/features/academies/data/repositories/academy_repository_impl.dart';
import 'package:sports_platform/features/coaches/data/datasources/coach_local_data_source.dart';
import 'package:sports_platform/features/coaches/data/repositories/coach_repository_impl.dart';
import 'package:sports_platform/features/grounds/data/datasources/ground_local_data_source.dart';
import 'package:sports_platform/features/grounds/data/repositories/venue_repository_impl.dart';
import 'package:sports_platform/features/matches/data/datasources/match_local_data_source.dart';
import 'package:sports_platform/features/matches/data/repositories/match_repository_impl.dart';
import 'package:sports_platform/features/tournaments/data/datasources/tournament_local_data_source.dart';
import 'package:sports_platform/features/tournaments/data/repositories/tournament_repository_impl.dart';
import 'package:sports_platform/features/ai_assistant/data/repositories/mock_ai_assistant_gateway.dart';
import 'package:sports_platform/features/ai_assistant/data/repositories/mock_vector_search_repository.dart';
import 'package:sports_platform/features/ai_assistant/domain/entities/ai_enums.dart';

void main() {
  group('MockAiAssistantGateway Tool Calling & Actions Tests', () {
    late MockAiAssistantGateway gateway;

    setUp(() {
      final academyDS = AcademyLocalDataSourceImpl();
      final academyRepo = AcademyRepositoryImpl(localDataSource: academyDS);
      final venueDS = GroundLocalDataSource();
      final venueRepo = VenueRepositoryImpl(venueDS);
      final coachDS = CoachLocalDataSource();
      final coachRepo = CoachRepositoryImpl(coachDS);
      final matchDS = MatchLocalDataSource();
      final matchRepo = MatchRepositoryImpl(matchDS);
      final tournDS = TournamentLocalDataSource();
      final tournRepo = TournamentRepositoryImpl(tournDS, matchDS);
      final vectorRepo = MockVectorSearchRepository();

      gateway = MockAiAssistantGateway(
        academyRepository: academyRepo,
        venueRepository: venueRepo,
        coachRepository: coachRepo,
        matchRepository: matchRepo,
        tournamentRepository: tournRepo,
        vectorSearchRepository: vectorRepo,
      );
    });

    test('sendMessage triggers academy search tool and returns rich results',
        () async {
      final response = await gateway.sendMessage(
        conversationId: 'conv_test_1',
        userText: 'Find cricket academies in Jaipur',
      );

      expect(response.role, equals(AiRole.assistant));
      expect(response.searchResults.isNotEmpty, isTrue);
      expect(response.searchResults.first.type,
          equals(AiSearchResultType.academy));
      expect(response.citations.isNotEmpty, isTrue);
    });

    test(
        'sendMessage triggers venue booking intent with confirmation-gated action',
        () async {
      final response = await gateway.sendMessage(
        conversationId: 'conv_test_2',
        userText: 'Show badminton courts',
      );

      expect(response.searchResults.isNotEmpty, isTrue);
      expect(response.actions.any((a) => a.requiresConfirmation), isTrue);
    });

    test('conversation history and clear works correctly', () async {
      const convId = 'conv_hist_1';
      await gateway.sendMessage(conversationId: convId, userText: 'Hello AI');

      final convs = await gateway.getConversations();
      expect(convs.any((c) => c.id == convId), isTrue);

      await gateway.clearConversation(convId);
      final clearedConv = await gateway.getConversationById(convId);
      expect(clearedConv?.messages.isEmpty, isTrue);
    });
  });
}
