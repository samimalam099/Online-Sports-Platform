import 'dart:async';
import '../../../grounds/domain/entities/ground_enums.dart';
import '../../../academies/domain/repositories/academy_repository.dart';
import '../../../coaches/domain/repositories/coach_repository.dart';
import '../../../grounds/domain/repositories/venue_repository.dart';
import '../../../matches/domain/repositories/match_repository.dart';
import '../../../tournaments/domain/repositories/tournament_repository.dart';
import '../../domain/entities/ai_action.dart';
import '../../domain/entities/ai_citation.dart';
import '../../domain/entities/ai_conversation.dart';
import '../../domain/entities/ai_enums.dart';
import '../../domain/entities/ai_intent.dart';
import '../../domain/entities/ai_message.dart';
import '../../domain/entities/conversation_context.dart';
import '../../domain/repositories/ai_assistant_repository.dart';
import '../../domain/repositories/vector_search_repository.dart';
import '../../domain/services/intent_detector_service.dart';

class MockAiAssistantGateway implements AiAssistantRepository {
  final AcademyRepository _academyRepository;
  final VenueRepository _venueRepository;
  final CoachRepository _coachRepository;
  final MatchRepository _matchRepository;
  final TournamentRepository _tournamentRepository;
  final VectorSearchRepository _vectorSearchRepository;
  final IntentDetectorService _intentDetector;

  final Map<String, AiConversation> _conversations = {};

  MockAiAssistantGateway({
    required AcademyRepository academyRepository,
    required VenueRepository venueRepository,
    required CoachRepository coachRepository,
    required MatchRepository matchRepository,
    required TournamentRepository tournamentRepository,
    required VectorSearchRepository vectorSearchRepository,
    IntentDetectorService? intentDetector,
  })  : _academyRepository = academyRepository,
        _venueRepository = venueRepository,
        _coachRepository = coachRepository,
        _matchRepository = matchRepository,
        _tournamentRepository = tournamentRepository,
        _vectorSearchRepository = vectorSearchRepository,
        _intentDetector = intentDetector ?? IntentDetectorService();

  @override
  Future<AiMessage> sendMessage({
    required String conversationId,
    required String userText,
    String? userLocation,
  }) async {
    final stream = streamMessage(
      conversationId: conversationId,
      userText: userText,
      userLocation: userLocation,
    );
    late AiMessage lastMsg;
    await for (final msg in stream) {
      lastMsg = msg;
    }
    return lastMsg;
  }

  @override
  Stream<AiMessage> streamMessage({
    required String conversationId,
    required String userText,
    String? userLocation,
  }) async* {
    var conv = _conversations[conversationId] ??
        AiConversation(
          id: conversationId,
          title: userText.length > 25
              ? '${userText.substring(0, 25)}...'
              : userText,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          context: ConversationContext(
            conversationId: conversationId,
            updatedAt: DateTime.now(),
          ),
        );

    // Add user message
    final userMsg = AiMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}_user',
      conversationId: conversationId,
      role: AiRole.user,
      content: userText,
      timestamp: DateTime.now(),
    );

    conv = conv.copyWith(
      messages: [...conv.messages, userMsg],
      updatedAt: DateTime.now(),
    );

    // Detect intent & context
    final intent =
        _intentDetector.detectIntent(query: userText, context: conv.context);
    final responsePayload = await _processIntent(
        intent: intent, userQuery: userText, context: conv.context);

    // Update conversation context entity memory
    final updatedContext = conv.context.copyWith(
      recentSport: intent.sport ?? conv.context.recentSport,
      recentLocation: intent.location ?? conv.context.recentLocation,
      recentAcademyId:
          responsePayload.recentAcademyId ?? conv.context.recentAcademyId,
      recentVenueId:
          responsePayload.recentVenueId ?? conv.context.recentVenueId,
      recentCoachId:
          responsePayload.recentCoachId ?? conv.context.recentCoachId,
      recentTournamentId:
          responsePayload.recentTournamentId ?? conv.context.recentTournamentId,
      recentMatchId:
          responsePayload.recentMatchId ?? conv.context.recentMatchId,
    );

    final aiMsgId = 'msg_${DateTime.now().millisecondsSinceEpoch}_ai';
    final fullText = responsePayload.textResponse;

    // Stream initial chunk
    yield AiMessage(
      id: aiMsgId,
      conversationId: conversationId,
      role: AiRole.assistant,
      content:
          fullText.length > 30 ? '${fullText.substring(0, 30)}...' : fullText,
      timestamp: DateTime.now(),
      isStreaming: true,
    );

    await Future.delayed(const Duration(milliseconds: 300));

    final finalAiMsg = AiMessage(
      id: aiMsgId,
      conversationId: conversationId,
      role: AiRole.assistant,
      content: fullText,
      timestamp: DateTime.now(),
      searchResults: responsePayload.searchResults,
      actions: responsePayload.actions,
      citations: responsePayload.citations,
      isStreaming: false,
    );

    conv = conv.copyWith(
      messages: [...conv.messages, finalAiMsg],
      context: updatedContext,
      updatedAt: DateTime.now(),
    );

    _conversations[conversationId] = conv;

    yield finalAiMsg;
  }

  Future<_IntentResponsePayload> _processIntent({
    required AiIntent intent,
    required String userQuery,
    required ConversationContext context,
  }) async {
    final searchResults = <AiSearchResult>[];
    final actions = <AiAction>[];
    final citations = <AiCitation>[];
    String textResponse = '';
    String? recentAcademyId;
    String? recentVenueId;
    String? recentCoachId;
    String? recentTournamentId;
    String? recentMatchId;

    switch (intent.type) {
      case AiIntentType.academySearch:
        final academyRes = await _academyRepository.getAcademies();
        final list = academyRes.dataOrNull ?? [];
        final filtered = list.where((a) {
          if (intent.sport != null &&
              !a.sports.map((s) => s.toLowerCase()).contains(intent.sport)) {
            return false;
          }
          if (intent.location != null &&
              !a.city.toLowerCase().contains(intent.location!)) return false;
          if (intent.maxPrice != null && a.startingPrice > intent.maxPrice!) {
            return false;
          }
          return true;
        }).toList();

        if (filtered.isNotEmpty) {
          recentAcademyId = filtered.first.id;
          textResponse =
              'I found ${filtered.length} academies matching your request:';
          for (final a in filtered) {
            searchResults.add(AiSearchResult(
              type: AiSearchResultType.academy,
              id: a.id,
              title: a.name,
              subtitle: '${a.city} • ⭐ ${a.rating}',
              imageUrl: a.coverImage,
              priceText: '₹${a.startingPrice.toStringAsFixed(0)}/mo',
              ratingText: '⭐ ${a.rating}',
              rawEntity: {'id': a.id, 'name': a.name},
            ));
            actions.add(AiAction(
              type: AiActionType.viewAcademy,
              title: 'View ${a.name}',
              payload: {'academyId': a.id},
            ));
          }
          citations.add(const AiCitation(
            title: 'Sports Platform Academies Database',
            source: 'Based on Sports Platform Data',
          ));
        } else {
          textResponse =
              'I couldn\'t find any academies matching your criteria. Try adjusting your sport or location filter.';
        }
        break;

      case AiIntentType.venueSearch:
      case AiIntentType.availabilitySearch:
        final list = await _venueRepository.getVenues();
        final filtered = list.where((v) {
          if (intent.sport != null &&
              !v.sports.map((s) => s.toLowerCase()).contains(intent.sport)) {
            return false;
          }
          if (intent.location != null &&
              !v.city.toLowerCase().contains(intent.location!)) return false;
          if (intent.maxPrice != null &&
              (v.startingPriceInPaise / 100) > intent.maxPrice!) return false;
          if (intent.isIndoor != null &&
              (v.indoorOutdoor == IndoorOutdoorType.indoor) !=
                  intent.isIndoor) {
            return false;
          }
          return true;
        }).toList();

        if (filtered.isNotEmpty) {
          recentVenueId = filtered.first.id;
          textResponse =
              'I found ${filtered.length} grounds/courts matching your request:';
          for (final v in filtered) {
            final isIndoor = v.indoorOutdoor == IndoorOutdoorType.indoor;
            searchResults.add(AiSearchResult(
              type: AiSearchResultType.venue,
              id: v.id,
              title: v.name,
              subtitle:
                  '${v.city} • ${isIndoor ? "Indoor" : "Outdoor"} • ⭐ ${v.rating}',
              imageUrl: v.coverImage,
              priceText:
                  '₹${(v.startingPriceInPaise / 100).toStringAsFixed(0)}/hr',
              ratingText: '⭐ ${v.rating}',
              rawEntity: {'id': v.id, 'name': v.name},
            ));
            actions.add(AiAction(
              type: AiActionType.viewVenue,
              title: 'View ${v.name}',
              payload: {'venueId': v.id},
            ));
            actions.add(AiAction(
              type: AiActionType.startBooking,
              title: 'Book ${v.name}',
              payload: {'venueId': v.id},
              requiresConfirmation: true,
            ));
          }
          citations.add(const AiCitation(
            title: 'Sports Platform Grounds & Courts Catalog',
            source: 'Based on Sports Platform Data',
          ));
        } else {
          textResponse =
              'No courts/grounds were found matching those exact filters.';
        }
        break;

      case AiIntentType.coachSearch:
        final list = await _coachRepository.getCoaches();
        final filtered = list.where((c) {
          if (intent.sport != null &&
              !c.sports.map((s) => s.toLowerCase()).contains(intent.sport)) {
            return false;
          }
          if (intent.location != null &&
              !c.city.toLowerCase().contains(intent.location!)) return false;
          if (intent.minExperienceYears != null &&
              c.experienceYears < intent.minExperienceYears!) return false;
          if (intent.maxPrice != null &&
              (c.startingPriceInPaise / 100) > intent.maxPrice!) return false;
          return true;
        }).toList();

        if (filtered.isNotEmpty) {
          recentCoachId = filtered.first.id;
          textResponse =
              'I found ${filtered.length} coaches matching your criteria:';
          for (final c in filtered) {
            searchResults.add(AiSearchResult(
              type: AiSearchResultType.coach,
              id: c.id,
              title: c.name,
              subtitle: '${c.experienceYears} Yrs Exp • ⭐ ${c.rating}',
              imageUrl: c.profileImage,
              priceText:
                  '₹${(c.startingPriceInPaise / 100).toStringAsFixed(0)}/session',
              ratingText: '⭐ ${c.rating}',
              rawEntity: {'id': c.id, 'name': c.name},
            ));
            actions.add(AiAction(
              type: AiActionType.viewCoach,
              title: 'View Profile',
              payload: {'coachId': c.id},
            ));
          }
          citations.add(const AiCitation(
            title: 'Sports Platform Certified Coaches Network',
            source: 'Based on Sports Platform Data',
          ));
        } else {
          textResponse = 'No coaches were found for those specific filters.';
        }
        break;

      case AiIntentType.tournamentSearch:
        final list = await _tournamentRepository.getTournaments();
        final filtered = list.where((t) {
          if (intent.sport != null && t.sportId != intent.sport) return false;
          if (intent.location != null &&
              !t.city.toLowerCase().contains(intent.location!)) return false;
          return true;
        }).toList();

        if (filtered.isNotEmpty) {
          recentTournamentId = filtered.first.id;
          textResponse =
              'Here are ${filtered.length} tournaments happening soon:';
          for (final t in filtered) {
            searchResults.add(AiSearchResult(
              type: AiSearchResultType.tournament,
              id: t.id,
              title: t.name,
              subtitle:
                  '${t.sportName} • ${t.city} • Prize: ${t.prizePoolText}',
              imageUrl: t.coverImage,
              priceText:
                  'Entry: ₹${(t.entryFeeInPaise / 100).toStringAsFixed(0)}',
              ratingText: t.organizer.isVerified ? '✓ Verified' : null,
              rawEntity: {'id': t.id, 'name': t.name, 'sportId': t.sportId},
            ));
            actions.add(AiAction(
              type: AiActionType.viewTournament,
              title: 'View ${t.name}',
              payload: {'tournamentId': t.id},
            ));
          }
          citations.add(const AiCitation(
            title: 'Sports Platform Tournament Hub',
            source: 'Based on Sports Platform Data',
          ));
        } else {
          textResponse = 'No upcoming tournaments found for those filters.';
        }
        break;

      case AiIntentType.matchSearch:
        final list = await _matchRepository.getMatches();
        final filtered = list.where((m) {
          if (intent.sport != null && m.sportId != intent.sport) return false;
          return true;
        }).toList();

        if (filtered.isNotEmpty) {
          recentMatchId = filtered.first.id;
          textResponse = 'Here are ${filtered.length} upcoming/live matches:';
          for (final m in filtered) {
            searchResults.add(AiSearchResult(
              type: AiSearchResultType.match,
              id: m.id,
              title: '${m.teamAName} vs ${m.teamBName}',
              subtitle: '${m.sportName} • ${m.venueName} • ${m.scheduledDate}',
              priceText: m.status.label,
              ratingText: m.tournamentName,
              rawEntity: {'id': m.id, 'sportId': m.sportId},
            ));
            actions.add(AiAction(
              type: AiActionType.viewMatch,
              title: 'View Match Details',
              payload: {'matchId': m.id},
            ));
          }
          citations.add(const AiCitation(
            title: 'Sports Platform Live Match Center',
            source: 'Based on Sports Platform Data',
          ));
        } else {
          textResponse = 'No matches currently scheduled matching your query.';
        }
        break;

      case AiIntentType.sportsResearch:
      case AiIntentType.generalSportsQuestion:
      default:
        final docs = await _vectorSearchRepository.search(
          query: userQuery,
          sport: intent.sport,
        );
        if (docs.isNotEmpty) {
          textResponse = docs.first.content;
          citations.add(AiCitation(
            title: docs.first.title,
            source: docs.first.source,
          ));
        } else {
          textResponse =
              'I am your AI Sports Assistant. You can ask me about sports rules, find nearby grounds, coaches, academies, live matches, or tournaments!';
        }
        break;
    }

    return _IntentResponsePayload(
      textResponse: textResponse,
      searchResults: searchResults,
      actions: actions,
      citations: citations,
      recentAcademyId: recentAcademyId,
      recentVenueId: recentVenueId,
      recentCoachId: recentCoachId,
      recentTournamentId: recentTournamentId,
      recentMatchId: recentMatchId,
    );
  }

  @override
  Future<List<AiConversation>> getConversations() async {
    return _conversations.values.toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  @override
  Future<AiConversation?> getConversationById(String conversationId) async {
    return _conversations[conversationId];
  }

  @override
  Future<void> deleteConversation(String conversationId) async {
    _conversations.remove(conversationId);
  }

  @override
  Future<void> clearConversation(String conversationId) async {
    final conv = _conversations[conversationId];
    if (conv != null) {
      _conversations[conversationId] = conv.copyWith(
        messages: [],
        updatedAt: DateTime.now(),
      );
    }
  }
}

class _IntentResponsePayload {
  final String textResponse;
  final List<AiSearchResult> searchResults;
  final List<AiAction> actions;
  final List<AiCitation> citations;
  final String? recentAcademyId;
  final String? recentVenueId;
  final String? recentCoachId;
  final String? recentTournamentId;
  final String? recentMatchId;

  _IntentResponsePayload({
    required this.textResponse,
    required this.searchResults,
    required this.actions,
    required this.citations,
    this.recentAcademyId,
    this.recentVenueId,
    this.recentCoachId,
    this.recentTournamentId,
    this.recentMatchId,
  });
}
