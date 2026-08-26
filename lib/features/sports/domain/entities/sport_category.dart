enum SportCategory {
  all,
  indoor,
  outdoor,
  water,
  racket,
  team,
  individual,
  fitness,
}

extension SportCategoryX on SportCategory {
  String get value {
    switch (this) {
      case SportCategory.all:
        return 'ALL';
      case SportCategory.indoor:
        return 'INDOOR';
      case SportCategory.outdoor:
        return 'OUTDOOR';
      case SportCategory.water:
        return 'WATER';
      case SportCategory.racket:
        return 'RACKET';
      case SportCategory.team:
        return 'TEAM';
      case SportCategory.individual:
        return 'INDIVIDUAL';
      case SportCategory.fitness:
        return 'FITNESS';
    }
  }

  String get displayName {
    switch (this) {
      case SportCategory.all:
        return 'All Sports';
      case SportCategory.indoor:
        return 'Indoor';
      case SportCategory.outdoor:
        return 'Outdoor';
      case SportCategory.water:
        return 'Water Sports';
      case SportCategory.racket:
        return 'Racket';
      case SportCategory.team:
        return 'Team Sports';
      case SportCategory.individual:
        return 'Individual';
      case SportCategory.fitness:
        return 'Fitness';
    }
  }

  static SportCategory fromString(String categoryStr) {
    switch (categoryStr.toUpperCase()) {
      case 'INDOOR':
        return SportCategory.indoor;
      case 'OUTDOOR':
        return SportCategory.outdoor;
      case 'WATER':
        return SportCategory.water;
      case 'RACKET':
        return SportCategory.racket;
      case 'TEAM':
        return SportCategory.team;
      case 'INDIVIDUAL':
        return SportCategory.individual;
      case 'FITNESS':
        return SportCategory.fitness;
      default:
        return SportCategory.all;
    }
  }
}
