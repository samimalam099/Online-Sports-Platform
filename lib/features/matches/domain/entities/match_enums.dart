enum MatchType {
  friendly,
  league,
  tournament,
  knockout,
  practice,
  exhibition;

  String get label {
    switch (this) {
      case MatchType.friendly:
        return 'Friendly Match';
      case MatchType.league:
        return 'League Match';
      case MatchType.tournament:
        return 'Tournament Match';
      case MatchType.knockout:
        return 'Knockout Match';
      case MatchType.practice:
        return 'Practice Match';
      case MatchType.exhibition:
        return 'Exhibition Match';
    }
  }
}

enum MatchStatus {
  scheduled,
  live,
  completed,
  postponed,
  cancelled;

  String get label {
    switch (this) {
      case MatchStatus.scheduled:
        return 'Upcoming';
      case MatchStatus.live:
        return 'LIVE ●';
      case MatchStatus.completed:
        return 'Completed';
      case MatchStatus.postponed:
        return 'Postponed';
      case MatchStatus.cancelled:
        return 'Cancelled';
    }
  }
}

enum FixtureRound {
  groupStage,
  round1,
  round2,
  quarterFinal,
  semiFinal,
  thirdPlace,
  finalMatch;

  String get label {
    switch (this) {
      case FixtureRound.groupStage:
        return 'Group Stage';
      case FixtureRound.round1:
        return 'Round 1';
      case FixtureRound.round2:
        return 'Round 2';
      case FixtureRound.quarterFinal:
        return 'Quarter Final';
      case FixtureRound.semiFinal:
        return 'Semi Final';
      case FixtureRound.thirdPlace:
        return '3rd Place Playoff';
      case FixtureRound.finalMatch:
        return 'Final';
    }
  }
}

enum MatchFilterScope {
  nearby,
  allIndia;

  String get label {
    switch (this) {
      case MatchFilterScope.nearby:
        return 'Nearby';
      case MatchFilterScope.allIndia:
        return 'All India';
    }
  }
}
