class ConversationContext {
  final String conversationId;
  final String? recentSport;
  final String? recentLocation;
  final String? recentAcademyId;
  final String? recentVenueId;
  final String? recentCoachId;
  final String? recentTournamentId;
  final String? recentMatchId;
  final Map<String, dynamic> filters;
  final DateTime updatedAt;

  const ConversationContext({
    required this.conversationId,
    this.recentSport,
    this.recentLocation,
    this.recentAcademyId,
    this.recentVenueId,
    this.recentCoachId,
    this.recentTournamentId,
    this.recentMatchId,
    this.filters = const {},
    required this.updatedAt,
  });

  ConversationContext copyWith({
    String? conversationId,
    String? recentSport,
    String? recentLocation,
    String? recentAcademyId,
    String? recentVenueId,
    String? recentCoachId,
    String? recentTournamentId,
    String? recentMatchId,
    Map<String, dynamic>? filters,
    DateTime? updatedAt,
  }) {
    return ConversationContext(
      conversationId: conversationId ?? this.conversationId,
      recentSport: recentSport ?? this.recentSport,
      recentLocation: recentLocation ?? this.recentLocation,
      recentAcademyId: recentAcademyId ?? this.recentAcademyId,
      recentVenueId: recentVenueId ?? this.recentVenueId,
      recentCoachId: recentCoachId ?? this.recentCoachId,
      recentTournamentId: recentTournamentId ?? this.recentTournamentId,
      recentMatchId: recentMatchId ?? this.recentMatchId,
      filters: filters ?? this.filters,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'conversationId': conversationId,
      'recentSport': recentSport,
      'recentLocation': recentLocation,
      'recentAcademyId': recentAcademyId,
      'recentVenueId': recentVenueId,
      'recentCoachId': recentCoachId,
      'recentTournamentId': recentTournamentId,
      'recentMatchId': recentMatchId,
      'filters': filters,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory ConversationContext.fromJson(Map<String, dynamic> json) {
    return ConversationContext(
      conversationId: json['conversationId'] as String? ?? 'conv_default',
      recentSport: json['recentSport'] as String?,
      recentLocation: json['recentLocation'] as String?,
      recentAcademyId: json['recentAcademyId'] as String?,
      recentVenueId: json['recentVenueId'] as String?,
      recentCoachId: json['recentCoachId'] as String?,
      recentTournamentId: json['recentTournamentId'] as String?,
      recentMatchId: json['recentMatchId'] as String?,
      filters: (json['filters'] as Map<String, dynamic>?) ?? {},
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : DateTime.now(),
    );
  }
}
