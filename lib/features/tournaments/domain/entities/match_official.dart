enum OfficialRole {
  scorer,
  referee,
  umpire,
  official,
}

class MatchOfficial {
  final String id;
  final String matchId;
  final String officialId;
  final String officialName;
  final OfficialRole role;

  const MatchOfficial({
    required this.id,
    required this.matchId,
    required this.officialId,
    required this.officialName,
    this.role = OfficialRole.scorer,
  });
}
