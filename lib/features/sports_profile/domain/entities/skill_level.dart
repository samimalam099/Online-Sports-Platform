enum SkillLevel {
  beginner,
  intermediate,
  advanced,
  professional;

  String get displayName {
    switch (this) {
      case SkillLevel.beginner:
        return 'Beginner';
      case SkillLevel.intermediate:
        return 'Intermediate';
      case SkillLevel.advanced:
        return 'Advanced';
      case SkillLevel.professional:
        return 'Professional';
    }
  }

  String get description {
    switch (this) {
      case SkillLevel.beginner:
        return 'Learning fundamentals, causal recreational play';
      case SkillLevel.intermediate:
        return 'Regular player, good control & match experience';
      case SkillLevel.advanced:
        return 'Highly skilled, competitive tournament player';
      case SkillLevel.professional:
        return 'Elite athlete, certified professional level';
    }
  }
}
