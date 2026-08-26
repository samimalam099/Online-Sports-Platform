enum TeamRole {
  captain,
  viceCaptain,
  player,
  substitute,
  manager,
}

class TeamMember {
  final String teamId;
  final String playerId;
  final String playerName;
  final TeamRole role;
  final String status;
  final DateTime joinedAt;

  const TeamMember({
    required this.teamId,
    required this.playerId,
    required this.playerName,
    this.role = TeamRole.player,
    this.status = 'active',
    required this.joinedAt,
  });
}
