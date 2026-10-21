import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../academies/presentation/providers/academy_providers.dart';
import '../../../coaches/presentation/providers/coach_providers.dart';
import '../../../grounds/presentation/providers/ground_providers.dart';
import '../../../matches/presentation/providers/match_providers.dart';
import '../../../tournaments/presentation/providers/tournament_providers.dart';
import '../../data/repositories/mock_ai_assistant_gateway.dart';
import '../../data/repositories/mock_speech_to_text_repository.dart';
import '../../data/repositories/mock_text_to_speech_repository.dart';
import '../../data/repositories/mock_vector_search_repository.dart';
import '../../data/repositories/recommendation_repository_impl.dart';
import '../../domain/entities/ai_conversation.dart';

import '../../domain/entities/ai_enums.dart';
import '../../domain/entities/ai_message.dart';
import '../../domain/entities/ai_tool.dart';
import '../../domain/repositories/ai_assistant_repository.dart';
import '../../domain/repositories/recommendation_repository.dart';
import '../../domain/repositories/speech_to_text_repository.dart';
import '../../domain/repositories/text_to_speech_repository.dart';
import '../../domain/repositories/vector_search_repository.dart';
import '../../data/repositories/mock_ai_gateway.dart';
import '../../data/repositories/sports_knowledge_repository.dart';
import '../../data/services/text_to_speech_service.dart';
import '../../data/services/voice_input_service.dart';
import '../../domain/services/ai_gateway.dart';
import '../../domain/services/ai_tool_registry.dart';

import '../../data/services/mock_voice_assistant_service.dart';
import '../../../../core/providers/core_providers.dart';
import '../../domain/services/sports_recommendation_engine.dart';

final aiGatewayProvider = Provider<AiGateway>((ref) {
  final registry = ref.watch(aiToolRegistryProvider);
  final apiClient = ref.watch(apiClientProvider);
  return MockAiGateway(toolRegistry: registry, apiClient: apiClient);
});

final aiToolRegistryProvider = Provider<AiToolRegistry>((ref) {
  final registry = AiToolRegistry();
  // Register platform tools
  registry.registerTool(
    AiTool(
      name: 'searchAcademies',
      description: 'Search sports academies by sport, location, budget',
      inputSchema: {'type': 'object'},
      handler: (args) async => AiToolResult(
        toolCallId: 'tc_1',
        status: 'success',
        data: [
          {'id': 'acad_1', 'name': 'Apex Sports Academy'}
        ],
        createdAt: DateTime.now(),
      ),
    ),
  );
  return registry;
});

final voiceAssistantServiceProvider = Provider<VoiceAssistantService>((ref) {
  return MockVoiceAssistantService();
});

final sportsRecommendationEngineProvider =
    Provider<SportsRecommendationEngine>((ref) {
  return SportsRecommendationEngine();
});

final sportsKnowledgeRepositoryProvider =
    Provider<SportsKnowledgeRepository>((ref) {
  return SportsKnowledgeRepository();
});

final voiceInputServiceProvider = Provider<VoiceInputService>((ref) {
  return VoiceInputService();
});

final textToSpeechServiceProvider = Provider<TextToSpeechService>((ref) {
  return TextToSpeechService();
});

// Repositories
final vectorSearchRepositoryProvider = Provider<VectorSearchRepository>((ref) {
  return MockVectorSearchRepository();
});

final recommendationRepositoryProvider =
    Provider<RecommendationRepository>((ref) {
  final academyRepo = ref.watch(academyRepositoryProvider);
  final venueRepo = ref.watch(venueRepositoryProvider);
  final coachRepo = ref.watch(coachRepositoryProvider);
  final matchRepo = ref.watch(matchRepositoryProvider);
  final tournamentRepo = ref.watch(tournamentRepositoryProvider);

  return RecommendationRepositoryImpl(
    academyRepository: academyRepo,
    venueRepository: venueRepo,
    coachRepository: coachRepo,
    matchRepository: matchRepo,
    tournamentRepository: tournamentRepo,
  );
});

final aiAssistantRepositoryProvider = Provider<AiAssistantRepository>((ref) {
  final academyRepo = ref.watch(academyRepositoryProvider);
  final venueRepo = ref.watch(venueRepositoryProvider);
  final coachRepo = ref.watch(coachRepositoryProvider);
  final matchRepo = ref.watch(matchRepositoryProvider);
  final tournamentRepo = ref.watch(tournamentRepositoryProvider);
  final vectorRepo = ref.watch(vectorSearchRepositoryProvider);

  return MockAiAssistantGateway(
    academyRepository: academyRepo,
    venueRepository: venueRepo,
    coachRepository: coachRepo,
    matchRepository: matchRepo,
    tournamentRepository: tournamentRepo,
    vectorSearchRepository: vectorRepo,
  );
});

final speechToTextRepositoryProvider = Provider<SpeechToTextRepository>((ref) {
  return MockSpeechToTextRepository();
});

final textToSpeechRepositoryProvider = Provider<TextToSpeechRepository>((ref) {
  return MockTextToSpeechRepository();
});

// Active Conversation Notifier
final activeConversationIdProvider = StateProvider<String>((ref) {
  return 'conv_${DateTime.now().millisecondsSinceEpoch}';
});

class AiChatNotifier extends StateNotifier<AsyncValue<List<AiMessage>>> {
  final AiAssistantRepository _repository;
  final String _conversationId;

  AiChatNotifier(this._repository, this._conversationId)
      : super(const AsyncValue.data([])) {
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final conv = await _repository.getConversationById(_conversationId);
    if (conv != null) {
      state = AsyncValue.data(conv.messages);
    }
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;
    final currentList = state.value ?? [];

    // Temporary optimistic user message
    final tempUserMsg = AiMessage(
      id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
      conversationId: _conversationId,
      role: AiRole.user,
      content: text,
      timestamp: DateTime.now(),
    );

    // Optimistic streaming indicator
    final tempAiMsg = AiMessage(
      id: 'temp_ai_${DateTime.now().millisecondsSinceEpoch}',
      conversationId: _conversationId,
      role: AiRole.assistant,
      content: 'Thinking...',
      timestamp: DateTime.now(),
      isStreaming: true,
    );

    state = AsyncValue.data([...currentList, tempUserMsg, tempAiMsg]);

    try {
      final stream = _repository.streamMessage(
        conversationId: _conversationId,
        userText: text,
      );

      await for (final aiMsg in stream) {
        final updatedList = state.value ?? [];
        final filteredList = updatedList
            .where((m) => m.id != tempAiMsg.id && m.id != aiMsg.id)
            .toList();

        state = AsyncValue.data([...filteredList, aiMsg]);
      }
    } catch (e) {
      final errorMsg = AiMessage(
        id: 'err_${DateTime.now().millisecondsSinceEpoch}',
        conversationId: _conversationId,
        role: AiRole.assistant,
        content:
            'Sorry, I ran into an issue connecting to the AI assistant gateway. Please try again.',
        timestamp: DateTime.now(),
        hasError: true,
        errorMessage: e.toString(),
      );

      final filteredList =
          (state.value ?? []).where((m) => m.id != tempAiMsg.id).toList();
      state = AsyncValue.data([...filteredList, errorMsg]);
    }
  }

  Future<void> clearChat() async {
    await _repository.clearConversation(_conversationId);
    state = const AsyncValue.data([]);
  }
}

final aiChatNotifierProvider = StateNotifierProvider.family<AiChatNotifier,
    AsyncValue<List<AiMessage>>, String>((ref, convId) {
  final repo = ref.watch(aiAssistantRepositoryProvider);
  return AiChatNotifier(repo, convId);
});

// Past Conversations List Provider
final aiConversationsProvider =
    FutureProvider<List<AiConversation>>((ref) async {
  final repo = ref.watch(aiAssistantRepositoryProvider);
  return repo.getConversations();
});

// Voice Input Notifier
class VoiceInputNotifier extends StateNotifier<VoiceState> {
  final SpeechToTextRepository _sttRepo;
  VoiceInputNotifier(this._sttRepo) : super(VoiceState.idle);

  Future<Stream<String>?> startListening() async {
    final permission = await _sttRepo.requestPermission();
    if (permission == VoicePermissionState.granted) {
      state = VoiceState.listening;
      return _sttRepo.startListening();
    } else {
      state = VoiceState.error;
      return null;
    }
  }

  Future<void> stopListening() async {
    state = VoiceState.processing;
    await _sttRepo.stopListening();
    state = VoiceState.idle;
  }
}

final voiceInputProvider =
    StateNotifierProvider<VoiceInputNotifier, VoiceState>((ref) {
  final sttRepo = ref.watch(speechToTextRepositoryProvider);
  return VoiceInputNotifier(sttRepo);
});
