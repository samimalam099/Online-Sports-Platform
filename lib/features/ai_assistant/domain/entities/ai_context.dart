import 'ai_tool.dart';

class AiContext {
  final String userId;
  final String? currentSport;
  final String? currentLocationContext;
  final String? currentEntity;
  final List<AiToolResult> recentToolResults;
  final String? conversationSummary;

  const AiContext({
    required this.userId,
    this.currentSport,
    this.currentLocationContext,
    this.currentEntity,
    this.recentToolResults = const [],
    this.conversationSummary,
  });

  AiContext copyWith({
    String? userId,
    String? currentSport,
    String? currentLocationContext,
    String? currentEntity,
    List<AiToolResult>? recentToolResults,
    String? conversationSummary,
  }) {
    return AiContext(
      userId: userId ?? this.userId,
      currentSport: currentSport ?? this.currentSport,
      currentLocationContext:
          currentLocationContext ?? this.currentLocationContext,
      currentEntity: currentEntity ?? this.currentEntity,
      recentToolResults: recentToolResults ?? this.recentToolResults,
      conversationSummary: conversationSummary ?? this.conversationSummary,
    );
  }
}
