class Standing {
  final String competitionId;
  final String participantId;
  final String participantName;
  final int played;
  final int won;
  final int drawn;
  final int lost;
  final int points;
  final int scoreFor;
  final int scoreAgainst;
  final int difference;
  final int rank;

  const Standing({
    required this.competitionId,
    required this.participantId,
    required this.participantName,
    required this.played,
    required this.won,
    required this.drawn,
    required this.lost,
    required this.points,
    required this.scoreFor,
    required this.scoreAgainst,
    required this.difference,
    required this.rank,
  });
}
