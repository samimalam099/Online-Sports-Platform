class PointsTableEntry {
  final int rank;
  final String participantId;
  final String participantName;
  final String participantLogo;
  final int played;
  final int won;
  final int lost;
  final int drawn;
  final int points;
  final double netRunRate; // For Cricket NRR or Football GD
  final String recentForm; // e.g. "W-W-L-D-W"

  const PointsTableEntry({
    required this.rank,
    required this.participantId,
    required this.participantName,
    required this.participantLogo,
    required this.played,
    required this.won,
    required this.lost,
    required this.drawn,
    required this.points,
    required this.netRunRate,
    this.recentForm = 'W-W-L',
  });
}

class PointsTable {
  final String tournamentId;
  final String groupName; // e.g. "Group A", "Overall Standings"
  final List<PointsTableEntry> entries;

  const PointsTable({
    required this.tournamentId,
    required this.groupName,
    required this.entries,
  });
}
