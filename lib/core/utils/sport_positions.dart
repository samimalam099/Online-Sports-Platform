class SportPositionInfo {
  final String sportName;
  final String sportIcon;
  final List<String> positions;

  const SportPositionInfo({
    required this.sportName,
    required this.sportIcon,
    required this.positions,
  });
}

class SportPositions {
  static const List<SportPositionInfo> allSports = [
    SportPositionInfo(
      sportName: 'Cricket',
      sportIcon: '🏏',
      positions: [
        'Batsman',
        'Bowler',
        'All-Rounder',
        'Wicket Keeper',
        'Opening Batsman',
        'Spin Bowler',
        'Pace Bowler',
      ],
    ),
    SportPositionInfo(
      sportName: 'Football',
      sportIcon: '⚽',
      positions: [
        'Forward (FW)',
        'Midfielder (MF)',
        'Defender (DF)',
        'Goalkeeper (GK)',
        'Striker (ST)',
        'Winger (LW/RW)',
        'Center Back (CB)',
      ],
    ),
    SportPositionInfo(
      sportName: 'Basketball',
      sportIcon: '🏀',
      positions: [
        'Point Guard (PG)',
        'Shooting Guard (SG)',
        'Small Forward (SF)',
        'Power Forward (PF)',
        'Center (C)',
      ],
    ),
    SportPositionInfo(
      sportName: 'Volleyball',
      sportIcon: '🏐',
      positions: [
        'Setter',
        'Outside Hitter',
        'Middle Blocker',
        'Opposite Hitter',
        'Libero',
      ],
    ),
    SportPositionInfo(
      sportName: 'Badminton',
      sportIcon: '🏸',
      positions: [
        'Singles Player',
        'Doubles Specialist',
        'Mixed Doubles Player',
      ],
    ),
    SportPositionInfo(
      sportName: 'Tennis',
      sportIcon: '🎾',
      positions: [
        'Baseline Player',
        'Serve & Volleyer',
        'All-Court Player',
      ],
    ),
    SportPositionInfo(
      sportName: 'Table Tennis',
      sportIcon: '🏓',
      positions: [
        'Offensive Attacker',
        'Defensive Chopper',
        'Counter-Pusher',
      ],
    ),
    SportPositionInfo(
      sportName: 'Kabaddi',
      sportIcon: '🤼',
      positions: [
        'Raider',
        'Left Corner Defender',
        'Right Corner Defender',
        'Cover Defender',
        'All-Rounder',
      ],
    ),
    SportPositionInfo(
      sportName: 'Kho-Kho',
      sportIcon: '🏃',
      positions: [
        'Chaser',
        'Active Chaser',
        'Runner / Defender',
        'Wazir Specialist',
        'Kho Giver',
        'All-Rounder',
      ],
    ),
    SportPositionInfo(
      sportName: 'Hockey',
      sportIcon: '🏑',
      positions: [
        'Forward / Striker',
        'Midfielder / Half-Back',
        'Full-Back / Defender',
        'Goalkeeper',
      ],
    ),
    SportPositionInfo(
      sportName: 'Chess',
      sportIcon: '♟️',
      positions: [
        'Classical Player',
        'Rapid / Blitz Specialist',
        'Grandmaster Aspirant',
      ],
    ),
  ];

  static List<String> getPositionsForSport(String sport) {
    final s = sport.toLowerCase().trim();
    for (final info in allSports) {
      if (s.contains(info.sportName.toLowerCase()) ||
          info.sportName.toLowerCase().contains(s)) {
        return info.positions;
      }
    }
    // Default fallback positions if custom sport
    return const [
      'Main Player',
      'Captain',
      'Substitute',
      'All-Rounder',
    ];
  }

  static String getSportIcon(String sport) {
    final s = sport.toLowerCase().trim();
    for (final info in allSports) {
      if (s.contains(info.sportName.toLowerCase()) ||
          info.sportName.toLowerCase().contains(s)) {
        return info.sportIcon;
      }
    }
    return '🏆';
  }
}
