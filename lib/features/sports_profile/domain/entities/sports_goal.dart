enum SportsGoal {
  learnSport,
  improveSkills,
  fitness,
  playCasually,
  compete,
  joinTournaments,
  findTeammates,
  findAcademy,
  findCoach,
  bookGrounds,
  analyzePerformance;

  String get displayName {
    switch (this) {
      case SportsGoal.learnSport:
        return 'Learn a Sport';
      case SportsGoal.improveSkills:
        return 'Improve Skills';
      case SportsGoal.fitness:
        return 'Fitness & Wellness';
      case SportsGoal.playCasually:
        return 'Play Casually';
      case SportsGoal.compete:
        return 'Competitive Play';
      case SportsGoal.joinTournaments:
        return 'Join Tournaments';
      case SportsGoal.findTeammates:
        return 'Find Teammates';
      case SportsGoal.findAcademy:
        return 'Find Academy';
      case SportsGoal.findCoach:
        return 'Find Coach';
      case SportsGoal.bookGrounds:
        return 'Book Grounds';
      case SportsGoal.analyzePerformance:
        return 'Analyze Performance';
    }
  }
}
