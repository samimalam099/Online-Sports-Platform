enum AiActionType {
  viewAcademy,
  viewVenue,
  viewCoach,
  viewMatch,
  viewTournament,
  startBooking,
  startJoinAcademy,
  startTournamentRegister,
}

class AiAction {
  final AiActionType type;
  final String title;
  final Map<String, dynamic> payload;
  final bool requiresConfirmation;

  const AiAction({
    required this.type,
    required this.title,
    required this.payload,
    this.requiresConfirmation = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'title': title,
      'payload': payload,
      'requiresConfirmation': requiresConfirmation,
    };
  }

  factory AiAction.fromJson(Map<String, dynamic> json) {
    return AiAction(
      type: AiActionType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => AiActionType.viewVenue,
      ),
      title: json['title'] as String? ?? 'View Action',
      payload: (json['payload'] as Map<String, dynamic>?) ?? {},
      requiresConfirmation: json['requiresConfirmation'] as bool? ?? false,
    );
  }
}
