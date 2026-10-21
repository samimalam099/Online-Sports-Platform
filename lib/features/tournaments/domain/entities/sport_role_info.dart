class SportRoleInfo {
  final String role;
  final String icon;
  final String description;

  const SportRoleInfo({
    required this.role,
    required this.icon,
    required this.description,
  });
}

String getSportIcon(String sportId, String sportName) {
  final s = '${sportId.toLowerCase()} ${sportName.toLowerCase()}';
  if (s.contains('football') || s.contains('soccer')) return '⚽️';
  if (s.contains('cricket')) return '🏏';
  if (s.contains('basketball')) return '🏀';
  if (s.contains('volleyball')) return '🏐';
  if (s.contains('kabaddi')) return '🤼';
  if (s.contains('badminton')) return '🏸';
  if (s.contains('tennis')) return '🎾';
  if (s.contains('hockey')) return '🏑';
  return '🏆';
}

List<SportRoleInfo> getSportRoles(String sportId, String sportName) {
  final s = '${sportId.toLowerCase()} ${sportName.toLowerCase()}';

  if (s.contains('cricket')) {
    return const [
      SportRoleInfo(
        role: 'Batsman',
        icon: '🏏',
        description: 'Top / Middle Order Batter',
      ),
      SportRoleInfo(
        role: 'Fast Bowler',
        icon: '⚡',
        description: 'Pace & Seam Bowler',
      ),
      SportRoleInfo(
        role: 'Spin Bowler',
        icon: '🌀',
        description: 'Slow & Spin Bowler',
      ),
      SportRoleInfo(
        role: 'All-Rounder',
        icon: '⭐️',
        description: 'Batting & Bowling Skill',
      ),
      SportRoleInfo(
        role: 'Wicket Keeper',
        icon: '🧤',
        description: 'Keeper Behind Stumps',
      ),
      SportRoleInfo(
        role: 'Captain',
        icon: '👑',
        description: 'Team Leader & Tactician',
      ),
    ];
  }

  if (s.contains('football') || s.contains('soccer')) {
    return const [
      SportRoleInfo(
        role: 'Goalkeeper',
        icon: '🧤',
        description: 'Goal Keeper & Shot Stopper',
      ),
      SportRoleInfo(
        role: 'Defender',
        icon: '🛡️',
        description: 'Center / Full Back Defense',
      ),
      SportRoleInfo(
        role: 'Midfielder',
        icon: '⚽️',
        description: 'Central & Winger Midfield',
      ),
      SportRoleInfo(
        role: 'Forward / Striker',
        icon: '🎯',
        description: 'Primary Goal Scorer',
      ),
      SportRoleInfo(
        role: 'Captain',
        icon: '👑',
        description: 'Team Leader & Captain',
      ),
    ];
  }

  if (s.contains('kabaddi')) {
    return const [
      SportRoleInfo(
        role: 'Raider',
        icon: '🏃',
        description: 'Attacking Raid Specialist',
      ),
      SportRoleInfo(
        role: 'Corner Defender',
        icon: '🛡️',
        description: 'Left / Right Corner Defense',
      ),
      SportRoleInfo(
        role: 'Cover Defender',
        icon: '🧱',
        description: 'Left / Right Cover Defense',
      ),
      SportRoleInfo(
        role: 'All-Rounder',
        icon: '⭐️',
        description: 'Raiding & Defending Skill',
      ),
      SportRoleInfo(
        role: 'Captain',
        icon: '👑',
        description: 'Team Leader & Captain',
      ),
    ];
  }

  if (s.contains('basketball')) {
    return const [
      SportRoleInfo(
        role: 'Point Guard (PG)',
        icon: '🏀',
        description: 'Playmaker & Ball Handler',
      ),
      SportRoleInfo(
        role: 'Shooting Guard (SG)',
        icon: '🎯',
        description: 'Perimeter Scorer',
      ),
      SportRoleInfo(
        role: 'Small Forward (SF)',
        icon: '⚡',
        description: 'Versatile Wing Scorer',
      ),
      SportRoleInfo(
        role: 'Power Forward (PF)',
        icon: '🏋️',
        description: 'Inside Scorer & Rebounder',
      ),
      SportRoleInfo(
        role: 'Center (C)',
        icon: '🛡️',
        description: 'Rim Protector & Post Player',
      ),
    ];
  }

  if (s.contains('volleyball')) {
    return const [
      SportRoleInfo(
        role: 'Setter',
        icon: '🏐',
        description: 'Play Constructor & Setter',
      ),
      SportRoleInfo(
        role: 'Outside Hitter',
        icon: '💥',
        description: 'Primary Wing Attacker',
      ),
      SportRoleInfo(
        role: 'Middle Blocker',
        icon: '🧱',
        description: 'Net Blocker & Quick Hitter',
      ),
      SportRoleInfo(
        role: 'Libero',
        icon: '🛡️',
        description: 'Defensive Specialist',
      ),
    ];
  }

  if (s.contains('badminton') || s.contains('tennis')) {
    return const [
      SportRoleInfo(
        role: 'Singles Player',
        icon: '🏸',
        description: 'Singles Match Player',
      ),
      SportRoleInfo(
        role: 'Doubles Specialist',
        icon: '👥',
        description: 'Doubles Pair Player',
      ),
    ];
  }

  if (s.contains('hockey')) {
    return const [
      SportRoleInfo(
        role: 'Goalkeeper',
        icon: '🧤',
        description: 'Goal Keeper',
      ),
      SportRoleInfo(
        role: 'Full Back',
        icon: '🛡️',
        description: 'Defensive Line',
      ),
      SportRoleInfo(
        role: 'Forward (FW)',
        icon: '⚽',
        description: 'Attacker / Striker',
      ),
      SportRoleInfo(
        role: 'Midfielder (MF)',
        icon: '🏃',
        description: 'Playmaker',
      ),
      SportRoleInfo(
        role: 'Defender (DF)',
        icon: '🛡️',
        description: 'Center/Full Back',
      ),
      SportRoleInfo(
        role: 'Goalkeeper (GK)',
        icon: '🧤',
        description: 'Goalie',
      ),
    ];
  }

  // Default to Cricket roles
  return const [
    SportRoleInfo(
      role: 'Batsman',
      icon: '🏏',
      description: 'Top/Middle Order Batter',
    ),
    SportRoleInfo(
      role: 'Bowler',
      icon: '⚾',
      description: 'Pace/Spin Bowler',
    ),
    SportRoleInfo(
      role: 'All-Rounder',
      icon: '⚡',
      description: 'Bat & Bowl',
    ),
    SportRoleInfo(
      role: 'Wicket Keeper',
      icon: '🧤',
      description: 'Keeper & Batter',
    ),
  ];
}
