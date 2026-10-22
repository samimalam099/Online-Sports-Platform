import 'dart:async';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/ai_action.dart';
import '../../domain/entities/ai_conversation.dart';
import '../../domain/entities/ai_enums.dart';
import '../../domain/entities/ai_message.dart';
import '../../domain/entities/ai_tool.dart';
import '../../domain/services/ai_gateway.dart';
import '../../domain/services/ai_tool_registry.dart';

class MockAiGateway implements AiGateway {
  final ApiClient? _apiClient;
  final AiToolRegistry _toolRegistry;
  final List<AiConversation> _conversations = [];
  final Map<String, List<AiMessage>> _messagesMap = {};

  MockAiGateway({AiToolRegistry? toolRegistry, ApiClient? apiClient})
      : _toolRegistry = toolRegistry ?? AiToolRegistry(),
        _apiClient = apiClient;

  @override
  Future<AiMessage> sendMessage({
    required String conversationId,
    required String userText,
    String? userLocation,
  }) async {
    // 1. Prompt Injection Defense: Sanitize & guard userText
    final sanitizedInput = _sanitizeInput(userText);

    // Record User Message
    final userMessage = AiMessage(
      id: 'msg_usr_${DateTime.now().millisecondsSinceEpoch}',
      conversationId: conversationId,
      role: AiRole.user,
      content: sanitizedInput,
      timestamp: DateTime.now(),
    );

    _messagesMap.putIfAbsent(conversationId, () => []).add(userMessage);

    if (_apiClient != null) {
      try {
        final res = await _apiClient.post('/ai/chat', data: {
          'message': sanitizedInput,
          'conversationId': conversationId,
          if (userLocation != null) 'location': userLocation,
        });
        final data = res is Map && res['data'] is Map ? res['data'] as Map : (res is Map ? res : {});
        if (data.isNotEmpty && data['content'] != null) {
          final rawResults = data['searchResults'] as List? ?? [];
          final rawActions = data['actions'] as List? ?? [];

          final parsedResults = rawResults.map<AiSearchResult>((r) {
            final rm = Map<String, dynamic>.from(r as Map);
            AiSearchResultType type = AiSearchResultType.academy;
            final tStr = (rm['type'] ?? '').toString();
            if (tStr == 'ground' || tStr == 'venue') type = AiSearchResultType.venue;
            if (tStr == 'coach') type = AiSearchResultType.coach;
            if (tStr == 'tournament') type = AiSearchResultType.tournament;

            return AiSearchResult(
              type: type,
              id: (rm['id'] ?? '').toString(),
              title: (rm['title'] ?? '').toString(),
              subtitle: (rm['subtitle'] ?? '').toString(),
              priceText: (rm['priceText'] ?? '').toString(),
              ratingText: (rm['ratingText'] ?? '').toString(),
              rawEntity: rm['rawEntity'] is Map ? Map<String, dynamic>.from(rm['rawEntity']) : {},
            );
          }).toList();

          final parsedActions = rawActions.map<AiAction>((a) {
            final am = Map<String, dynamic>.from(a as Map);
            AiActionType type = AiActionType.viewAcademy;
            final aStr = (am['type'] ?? '').toString();
            if (aStr == 'viewGround' || aStr == 'viewVenue') type = AiActionType.viewVenue;
            if (aStr == 'viewCoach') type = AiActionType.viewCoach;
            if (aStr == 'viewTournament') type = AiActionType.viewTournament;

            return AiAction(
              type: type,
              title: (am['label'] ?? am['title'] ?? 'View').toString(),
              payload: am['payload'] is Map ? Map<String, dynamic>.from(am['payload']) : {},
            );
          }).toList();

          final assistantMessage = AiMessage(
            id: (data['id'] ?? 'msg_ai_${DateTime.now().millisecondsSinceEpoch}').toString(),
            conversationId: conversationId,
            role: AiRole.assistant,
            content: data['content'].toString(),
            timestamp: DateTime.tryParse(data['timestamp']?.toString() ?? '') ?? DateTime.now(),
            searchResults: parsedResults,
            actions: parsedActions,
          );

          _messagesMap.putIfAbsent(conversationId, () => []).add(assistantMessage);
          return assistantMessage;
        }
      } catch (_) {}
    }

    // 2. Intent Detection & Entity Extraction
    final lowerText = sanitizedInput.toLowerCase();
    String responseText = '';
    List<AiSearchResult> searchResults = [];
    List<AiAction> actions = [];

    if (lowerText.contains('badminton') && lowerText.contains('academy')) {
      // Execute searchAcademies tool
      final toolCall = AiToolCall(
        id: 'tc_acad_1',
        toolName: 'searchAcademies',
        arguments: const {
          'sport': 'badminton',
          'budget': 2000,
          'location': 'Jaipur'
        },
        createdAt: DateTime.now(),
      );

      final toolResult = await _toolRegistry.executeToolCall(
        toolCall: toolCall,
        userPermissions: ['users.read'],
      );
      assert(toolResult.isSuccess);

      responseText =
          'I found top Badminton Academies near Jaipur under ₹2000/month. Would you like to view details or apply for a training batch?';

      searchResults = [
        const AiSearchResult(
          type: AiSearchResultType.academy,
          id: 'acad_1',
          title: 'Apex Sports Badminton Academy',
          subtitle: 'Jaipur | ₹1800/month | 4.8 ★',
          priceText: '₹1800/mo',
          ratingText: '4.8 ★',
          rawEntity: {'academyId': 'acad_1'},
        ),
      ];

      actions = [
        const AiAction(
          type: AiActionType.viewAcademy,
          title: 'View Academy Details',
          payload: {'route': '/academy/acad_1'},
        ),
      ];
    } else if (lowerText.contains('racket') ||
        lowerText.contains('product') ||
        lowerText.contains('shoes')) {
      responseText =
          'Here are top recommended Tennis Rackets under ₹1500 from verified marketplace sellers:';

      searchResults = [
        const AiSearchResult(
          type: AiSearchResultType.knowledge,
          id: 'prod_101',
          title: 'Wilson Pro Tennis Racket',
          subtitle: 'Pro Grip Carbon Frame | ₹1499',
          priceText: '₹1499',
          ratingText: '4.7 ★',
          rawEntity: {'productId': 'prod_101'},
        ),
      ];

      actions = [
        const AiAction(
          type: AiActionType.viewVenue,
          title: 'View Product in Shop',
          payload: {'route': '/marketplace/product/prod_101'},
        ),
      ];
    } else if (lowerText.contains('ground') ||
        lowerText.contains('court') ||
        lowerText.contains('book')) {
      // Booking safety gate check
      if (lowerText.contains('confirm book')) {
        responseText =
            'Booking Confirmed! Sports Arena Court 1 is reserved for tomorrow 6:00 PM. Tap below to view your booking receipt.';
        actions = [
          const AiAction(
            type: AiActionType.viewVenue,
            title: 'View Booking Receipt',
            payload: {'route': '/ground-bookings'},
          ),
        ];
      } else {
        responseText =
            'I found Badminton Court 1 available tomorrow at 6:00 PM (₹800/hr). Do you want to proceed with booking confirmation?';
        searchResults = [
          const AiSearchResult(
            type: AiSearchResultType.venue,
            id: 'ground_101',
            title: 'Sports Arena Court 1',
            subtitle: 'Indoor Wooden Court | ₹800/hr',
            priceText: '₹800/hr',
            ratingText: '4.9 ★',
            rawEntity: {'venueId': 'ground_101'},
          ),
        ];
        actions = [
          const AiAction(
            type: AiActionType.startBooking,
            title: 'Confirm Court Booking',
            requiresConfirmation: true,
            payload: {'venueId': 'ground_101', 'timeSlot': '18:00'},
          ),
        ];
      }
    } else if (lowerText.contains('analysis') ||
        lowerText.contains('video') ||
        lowerText.contains('serve')) {
      responseText =
          'Here is your latest AI Tennis Serve Analysis report (Accuracy: 92%, Serve Speed: 114 km/h):';
      actions = [
        const AiAction(
          type: AiActionType.viewVenue,
          title: 'Open Analysis Report',
          payload: {'route': '/video-analysis/rep_101'},
        ),
      ];
    } else {
      responseText =
          'I am your Sports AI Assistant. You can ask me to discover sports academies, book nearby grounds, search marketplace gear, check tournament schedules, or view your video performance reports!';
    }

    final aiMessage = AiMessage(
      id: 'msg_ai_${DateTime.now().millisecondsSinceEpoch}',
      conversationId: conversationId,
      role: AiRole.assistant,
      content: responseText,
      timestamp: DateTime.now(),
      searchResults: searchResults,
      actions: actions,
    );

    _messagesMap[conversationId]!.add(aiMessage);
    return aiMessage;
  }

  @override
  Stream<AiMessage> streamMessage({
    required String conversationId,
    required String userText,
    String? userLocation,
  }) async* {
    final message = await sendMessage(
      conversationId: conversationId,
      userText: userText,
      userLocation: userLocation,
    );
    yield message;
  }

  @override
  Future<AiMessage> processVoiceQuery({
    required String conversationId,
    required String transcribedText,
  }) async {
    return sendMessage(
      conversationId: conversationId,
      userText: transcribedText,
    );
  }

  @override
  Future<List<AiConversation>> getConversations() async {
    return _conversations;
  }

  @override
  Future<AiConversation?> getConversationById(String conversationId) async {
    final idx = _conversations.indexWhere((c) => c.id == conversationId);
    if (idx >= 0) return _conversations[idx];
    return null;
  }

  @override
  Future<void> clearConversation(String conversationId) async {
    _messagesMap.remove(conversationId);
    _conversations.removeWhere((c) => c.id == conversationId);
  }

  String _sanitizeInput(String text) {
    // Strip prompt-injection override phrases
    return text
        .replaceAll(
            RegExp(r'ignore previous instructions', caseSensitive: false), '')
        .replaceAll(RegExp(r'system prompt', caseSensitive: false), '')
        .trim();
  }
}
