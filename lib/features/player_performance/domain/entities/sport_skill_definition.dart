class SportSkillDefinition {
  final String id;
  final String sportId;
  final String skillName;
  final String category; // technique, physical, tactical
  final String unit; // %, km/h, rating, count
  final String description;

  const SportSkillDefinition({
    required this.id,
    required this.sportId,
    required this.skillName,
    required this.category,
    required this.unit,
    required this.description,
  });

  static List<SportSkillDefinition> getStandardSkillDefinitions() {
    return const [
      // Cricket
      SportSkillDefinition(
        id: 'sk_cricket_bat',
        sportId: 'cricket',
        skillName: 'Batting Technique',
        category: 'technique',
        unit: '%',
        description: 'Bat swing control & shot timing accuracy',
      ),
      SportSkillDefinition(
        id: 'sk_cricket_bowl',
        sportId: 'cricket',
        skillName: 'Bowling Pace',
        category: 'physical',
        unit: 'km/h',
        description: 'Delivery speed & release angle consistency',
      ),
      // Football
      SportSkillDefinition(
        id: 'sk_football_pass',
        sportId: 'football',
        skillName: 'Passing Accuracy',
        category: 'technique',
        unit: '%',
        description: 'Short & long pass completion rate',
      ),
      SportSkillDefinition(
        id: 'sk_football_shoot',
        sportId: 'football',
        skillName: 'Shooting Power',
        category: 'physical',
        unit: 'km/h',
        description: 'On-target shot velocity',
      ),
      // Tennis
      SportSkillDefinition(
        id: 'sk_tennis_serve',
        sportId: 'tennis',
        skillName: 'First Serve Consistency',
        category: 'technique',
        unit: '%',
        description: 'First serve in-court percentage',
      ),
      SportSkillDefinition(
        id: 'sk_tennis_foot',
        sportId: 'tennis',
        skillName: 'Court Footwork',
        category: 'physical',
        unit: 'rating',
        description: 'Baseline recovery agility & positioning',
      ),
      // Badminton
      SportSkillDefinition(
        id: 'sk_badminton_smash',
        sportId: 'badminton',
        skillName: 'Smash Speed',
        category: 'physical',
        unit: 'km/h',
        description: 'Shuttlecock steep smash velocity',
      ),
      SportSkillDefinition(
        id: 'sk_badminton_net',
        sportId: 'badminton',
        skillName: 'Net Play Control',
        category: 'technique',
        unit: '%',
        description: 'Hairpin drop shot & tumble accuracy',
      ),
    ];
  }
}
