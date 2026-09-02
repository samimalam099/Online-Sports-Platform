import 'tournament_enums.dart';

class TournamentTeamMember {
  final String id;
  final String teamId;
  final String playerId;
  final String playerName;
  final String playerAvatar;
  final TeamMemberRole role;
  final String status;

  const TournamentTeamMember({
    required this.id,
    required this.teamId,
    required this.playerId,
    required this.playerName,
    required this.playerAvatar,
    required this.role,
    this.status = 'active',
  });
}
