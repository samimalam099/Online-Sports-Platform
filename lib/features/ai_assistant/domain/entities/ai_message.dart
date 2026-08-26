import 'ai_action.dart';
import 'ai_action_confirmation.dart';
import 'ai_citation.dart';
import 'ai_enums.dart';

class AiSearchResult {
  final AiSearchResultType type;
  final String id;
  final String title;
  final String subtitle;
  final String? imageUrl;
  final String? priceText;
  final String? ratingText;
  final Map<String, dynamic> rawEntity;

  const AiSearchResult({
    required this.type,
    required this.id,
    required this.title,
    required this.subtitle,
    this.imageUrl,
    this.priceText,
    this.ratingText,
    required this.rawEntity,
  });

  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'imageUrl': imageUrl,
      'priceText': priceText,
      'ratingText': ratingText,
      'rawEntity': rawEntity,
    };
  }

  factory AiSearchResult.fromJson(Map<String, dynamic> json) {
    return AiSearchResult(
      type: AiSearchResultType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => AiSearchResultType.knowledge,
      ),
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      imageUrl: json['imageUrl'] as String?,
      priceText: json['priceText'] as String?,
      ratingText: json['ratingText'] as String?,
      rawEntity: (json['rawEntity'] as Map<String, dynamic>?) ?? {},
    );
  }
}

class AiMessage {
  final String id;
  final String conversationId;
  final AiRole role;
  final String content;
  final DateTime timestamp;
  final List<AiSearchResult> searchResults;
  final List<AiAction> actions;
  final List<AiCitation> citations;
  final bool isStreaming;
  final bool hasError;
  final String? errorMessage;
  final AiActionConfirmation? actionConfirmation;
  final AiIntentType? intent;

  const AiMessage({
    required this.id,
    required this.conversationId,
    required this.role,
    required this.content,
    required this.timestamp,
    this.searchResults = const [],
    this.actions = const [],
    this.citations = const [],
    this.isStreaming = false,
    this.hasError = false,
    this.errorMessage,
    this.actionConfirmation,
    this.intent,
  });

  AiMessage copyWith({
    String? id,
    String? conversationId,
    AiRole? role,
    String? content,
    DateTime? timestamp,
    List<AiSearchResult>? searchResults,
    List<AiAction>? actions,
    List<AiCitation>? citations,
    bool? isStreaming,
    bool? hasError,
    String? errorMessage,
  }) {
    return AiMessage(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      role: role ?? this.role,
      content: content ?? this.content,
      timestamp: timestamp ?? this.timestamp,
      searchResults: searchResults ?? this.searchResults,
      actions: actions ?? this.actions,
      citations: citations ?? this.citations,
      isStreaming: isStreaming ?? this.isStreaming,
      hasError: hasError ?? this.hasError,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'conversationId': conversationId,
      'role': role.name,
      'content': content,
      'timestamp': timestamp.toIso8601String(),
      'searchResults': searchResults.map((r) => r.toJson()).toList(),
      'actions': actions.map((a) => a.toJson()).toList(),
      'citations': citations.map((c) => c.toJson()).toList(),
      'isStreaming': isStreaming,
      'hasError': hasError,
      'errorMessage': errorMessage,
    };
  }

  factory AiMessage.fromJson(Map<String, dynamic> json) {
    return AiMessage(
      id: json['id'] as String? ?? '',
      conversationId: json['conversationId'] as String? ?? 'conv_default',
      role: AiRole.values.firstWhere(
        (e) => e.name == json['role'],
        orElse: () => AiRole.assistant,
      ),
      content: json['content'] as String? ?? '',
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : DateTime.now(),
      searchResults: (json['searchResults'] as List<dynamic>?)
              ?.map((r) => AiSearchResult.fromJson(r as Map<String, dynamic>))
              .toList() ??
          const [],
      actions: (json['actions'] as List<dynamic>?)
              ?.map((a) => AiAction.fromJson(a as Map<String, dynamic>))
              .toList() ??
          const [],
      citations: (json['citations'] as List<dynamic>?)
              ?.map((c) => AiCitation.fromJson(c as Map<String, dynamic>))
              .toList() ??
          const [],
      isStreaming: json['isStreaming'] as bool? ?? false,
      hasError: json['hasError'] as bool? ?? false,
      errorMessage: json['errorMessage'] as String?,
    );
  }
}
