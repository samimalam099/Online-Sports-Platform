class TournamentPlayerStat {
  final String id;
  final String tournamentId;
  final String playerId;
  final String playerName;
  final String playerAvatar;
  final String sportId;
  final int matches;
  final int wins;
  final int losses;
  final Map<String, dynamic>
      sportMetrics; // e.g. {"runs": 245, "wickets": 8} or {"goals": 6, "assists": 3}

  const TournamentPlayerStat({
    required this.id,
    required this.tournamentId,
    required this.playerId,
    required this.playerName,
    required this.playerAvatar,
    required this.sportId,
    required this.matches,
    required this.wins,
    required this.losses,
    required this.sportMetrics,
  });
}

class TournamentTeamStat {
  final String teamId;
  final String teamName;
  final String teamLogo;
  final int matches;
  final int wins;
  final int draws;
  final int losses;
  final int points;
  final Map<String, dynamic> sportMetrics;

  const TournamentTeamStat({
    required this.teamId,
    required this.teamName,
    required this.teamLogo,
    required this.matches,
    required this.wins,
    required this.draws,
    required this.losses,
    required this.points,
    required this.sportMetrics,
  });
}

class TournamentLeaderboard {
  final String tournamentId;
  final List<TournamentPlayerStat> topPlayers;
  final List<TournamentTeamStat> topTeams;

  const TournamentLeaderboard({
    required this.tournamentId,
    required this.topPlayers,
    required this.topTeams,
  });
}
