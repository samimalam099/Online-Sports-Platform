import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../utils/sport_image_resolver.dart';

/// Comprehensive visual configuration for each sport in Playxera.
class SportVisualConfig {
  final String key;
  final String displayName;
  final List<Color> gradientColors;
  final Color accentColor;
  final String emoji;
  final String playerFormat;
  final String environment;
  final IconData? fallbackIcon;
  final Widget Function(double size, Color accentColor)? customPainter;

  const SportVisualConfig({
    required this.key,
    required this.displayName,
    required this.gradientColors,
    required this.accentColor,
    required this.emoji,
    required this.playerFormat,
    required this.environment,
    this.fallbackIcon,
    this.customPainter,
  });
}

/// Registry mapping every sport to authentic colors, typography, formats, and vector graphics.
class SportVisualRegistry {
  static const Map<String, SportVisualConfig> _registry = {
    'cricket': SportVisualConfig(
      key: 'cricket',
      displayName: 'Cricket',
      gradientColors: [Color(0xFF0F5132), Color(0xFF198754)],
      accentColor: Color(0xFF20C997),
      emoji: '🏏',
      playerFormat: '11 vs 11',
      environment: 'Outdoor Turf',
      fallbackIcon: Icons.sports_cricket_rounded,
    ),
    'football': SportVisualConfig(
      key: 'football',
      displayName: 'Football',
      gradientColors: [Color(0xFF1D4ED8), Color(0xFF38BDF8)],
      accentColor: Color(0xFF60A5FA),
      emoji: '⚽',
      playerFormat: '7v7 / 11v11',
      environment: 'Astro Turf',
      fallbackIcon: Icons.sports_soccer_rounded,
    ),
    'badminton': SportVisualConfig(
      key: 'badminton',
      displayName: 'Badminton',
      gradientColors: [Color(0xFF701A75), Color(0xFFD946EF)],
      accentColor: Color(0xFFF472B6),
      emoji: '🏸',
      playerFormat: 'Singles / Doubles',
      environment: 'Wooden Court',
      customPainter: _paintBadminton,
      fallbackIcon: Icons.sports_tennis_rounded,
    ),
    'tennis': SportVisualConfig(
      key: 'tennis',
      displayName: 'Tennis',
      gradientColors: [Color(0xFF15803D), Color(0xFF84CC16)],
      accentColor: Color(0xFFA3E635),
      emoji: '🎾',
      playerFormat: 'Singles / Doubles',
      environment: 'Clay / Hard Court',
      fallbackIcon: Icons.sports_tennis_rounded,
    ),
    'basketball': SportVisualConfig(
      key: 'basketball',
      displayName: 'Basketball',
      gradientColors: [Color(0xFFC2410C), Color(0xFFF97316)],
      accentColor: Color(0xFFFB923C),
      emoji: '🏀',
      playerFormat: '3v3 / 5v5',
      environment: 'Hard Court',
      fallbackIcon: Icons.sports_basketball_rounded,
    ),
    'volleyball': SportVisualConfig(
      key: 'volleyball',
      displayName: 'Volleyball',
      gradientColors: [Color(0xFFB45309), Color(0xFFFBBF24)],
      accentColor: Color(0xFFFDE047),
      emoji: '🏐',
      playerFormat: '6 vs 6',
      environment: 'Indoor / Sand',
      fallbackIcon: Icons.sports_volleyball_rounded,
    ),
    'table-tennis': SportVisualConfig(
      key: 'table-tennis',
      displayName: 'Table Tennis',
      gradientColors: [Color(0xFF991B1B), Color(0xFFEF4444)],
      accentColor: Color(0xFFF87171),
      emoji: '🏓',
      playerFormat: '1v1 / 2v2',
      environment: 'Indoor Table',
      customPainter: _paintTableTennis,
      fallbackIcon: Icons.sports_tennis_rounded,
    ),
    'archery': SportVisualConfig(
      key: 'archery',
      displayName: 'Archery',
      gradientColors: [Color(0xFFB91C1C), Color(0xFFF59E0B)],
      accentColor: Color(0xFFFBBF24),
      emoji: '🏹',
      playerFormat: 'Individual Target',
      environment: 'Target Range',
      customPainter: _paintArchery,
      fallbackIcon: Icons.adjust_rounded,
    ),
    'athletics': SportVisualConfig(
      key: 'athletics',
      displayName: 'Athletics',
      gradientColors: [Color(0xFFC2410C), Color(0xFFFB923C)],
      accentColor: Color(0xFFFDBA74),
      emoji: '🏃',
      playerFormat: 'Track & Field',
      environment: 'Running Track',
      customPainter: _paintAthletics,
      fallbackIcon: Icons.directions_run_rounded,
    ),
    'swimming': SportVisualConfig(
      key: 'swimming',
      displayName: 'Swimming',
      gradientColors: [Color(0xFF0369A1), Color(0xFF06B6D4)],
      accentColor: Color(0xFF38BDF8),
      emoji: '🏊',
      playerFormat: 'Individual / Relay',
      environment: 'Olympic Pool',
      fallbackIcon: Icons.pool_rounded,
    ),
    'kabaddi': SportVisualConfig(
      key: 'kabaddi',
      displayName: 'Kabaddi',
      gradientColors: [Color(0xFF9A3412), Color(0xFFEA580C)],
      accentColor: Color(0xFFFB923C),
      emoji: '🤼',
      playerFormat: '7 vs 7',
      environment: 'Kabaddi Mat',
      fallbackIcon: Icons.sports_kabaddi_rounded,
    ),
    'kho-kho': SportVisualConfig(
      key: 'kho-kho',
      displayName: 'Kho-Kho',
      gradientColors: [Color(0xFF047857), Color(0xFF10B981)],
      accentColor: Color(0xFF34D399),
      emoji: '🏃',
      playerFormat: '9 Chasers / 3 Runners',
      environment: 'Outdoor Ground',
      fallbackIcon: Icons.directions_run_rounded,
    ),
    'hockey': SportVisualConfig(
      key: 'hockey',
      displayName: 'Hockey',
      gradientColors: [Color(0xFF1D4ED8), Color(0xFF0284C7)],
      accentColor: Color(0xFF38BDF8),
      emoji: '🏑',
      playerFormat: '11 vs 11',
      environment: 'Synthetic AstroTurf',
      fallbackIcon: Icons.sports_hockey_rounded,
    ),
    'pickleball': SportVisualConfig(
      key: 'pickleball',
      displayName: 'Pickleball',
      gradientColors: [Color(0xFF4D7C0F), Color(0xFFA3E635)],
      accentColor: Color(0xFFBEF264),
      emoji: '🎾',
      playerFormat: 'Singles / Doubles',
      environment: 'Pickleball Court',
      customPainter: _paintPickleball,
      fallbackIcon: Icons.sports_tennis_rounded,
    ),
    'squash': SportVisualConfig(
      key: 'squash',
      displayName: 'Squash',
      gradientColors: [Color(0xFF1E3A8A), Color(0xFF2563EB)],
      accentColor: Color(0xFF60A5FA),
      emoji: '🎾',
      playerFormat: '1 vs 1',
      environment: 'Glass Court',
      fallbackIcon: Icons.sports_handball_rounded,
    ),
    'boxing': SportVisualConfig(
      key: 'boxing',
      displayName: 'Boxing',
      gradientColors: [Color(0xFF881337), Color(0xFFE11D48)],
      accentColor: Color(0xFFFB7185),
      emoji: '🥊',
      playerFormat: 'Combat 1v1',
      environment: 'Boxing Ring',
      fallbackIcon: Icons.sports_mma_rounded,
    ),
    'mma': SportVisualConfig(
      key: 'mma',
      displayName: 'MMA',
      gradientColors: [Color(0xFF3F3F46), Color(0xFF71717A)],
      accentColor: Color(0xFFA1A1AA),
      emoji: '🥋',
      playerFormat: 'Mixed Martial Arts',
      environment: 'Octagon Cage',
      fallbackIcon: Icons.sports_martial_arts_rounded,
    ),
    'wrestling': SportVisualConfig(
      key: 'wrestling',
      displayName: 'Wrestling',
      gradientColors: [Color(0xFF4C1D95), Color(0xFF7C3AED)],
      accentColor: Color(0xFFA78BFA),
      emoji: '🤼',
      playerFormat: 'Freestyle / Greco',
      environment: 'Combat Mat',
      fallbackIcon: Icons.sports_kabaddi_rounded,
    ),
    'handball': SportVisualConfig(
      key: 'handball',
      displayName: 'Handball',
      gradientColors: [Color(0xFF0E7490), Color(0xFF22D3EE)],
      accentColor: Color(0xFF67E8F9),
      emoji: '🤾',
      playerFormat: '7 vs 7',
      environment: 'Indoor Court',
      fallbackIcon: Icons.sports_handball_rounded,
    ),
    'rugby': SportVisualConfig(
      key: 'rugby',
      displayName: 'Rugby',
      gradientColors: [Color(0xFF064E3B), Color(0xFF059669)],
      accentColor: Color(0xFF34D399),
      emoji: '🏉',
      playerFormat: '7s / 15s',
      environment: 'Grass Pitch',
      fallbackIcon: Icons.sports_rugby_rounded,
    ),
    'padel': SportVisualConfig(
      key: 'padel',
      displayName: 'Padel',
      gradientColors: [Color(0xFF0284C7), Color(0xFF38BDF8)],
      accentColor: Color(0xFF7DD3FC),
      emoji: '🎾',
      playerFormat: 'Doubles (2v2)',
      environment: 'Enclosed Glass Court',
      fallbackIcon: Icons.sports_tennis_rounded,
    ),
    'chess': SportVisualConfig(
      key: 'chess',
      displayName: 'Chess',
      gradientColors: [Color(0xFF1E293B), Color(0xFF475569)],
      accentColor: Color(0xFF94A3B8),
      emoji: '♟️',
      playerFormat: '1 vs 1 Mind Sport',
      environment: 'Indoor Board',
      customPainter: _paintChess,
      fallbackIcon: Icons.shield_rounded,
    ),
    'cycling': SportVisualConfig(
      key: 'cycling',
      displayName: 'Cycling',
      gradientColors: [Color(0xFF15803D), Color(0xFF22C55E)],
      accentColor: Color(0xFF4ADE80),
      emoji: '🚴',
      playerFormat: 'Road / Track / MTB',
      environment: 'Velodrome / Road',
      fallbackIcon: Icons.directions_bike_rounded,
    ),
    'skating': SportVisualConfig(
      key: 'skating',
      displayName: 'Skating',
      gradientColors: [Color(0xFF6B21A8), Color(0xFFA855F7)],
      accentColor: Color(0xFFC084FC),
      emoji: '🛼',
      playerFormat: 'Speed / Artistic',
      environment: 'Skating Rink',
      fallbackIcon: Icons.skateboarding_rounded,
    ),
    'shooting': SportVisualConfig(
      key: 'shooting',
      displayName: 'Shooting',
      gradientColors: [Color(0xFF18181B), Color(0xFFEF4444)],
      accentColor: Color(0xFFF87171),
      emoji: '🎯',
      playerFormat: '10m / 50m Target',
      environment: 'Shooting Range',
      customPainter: _paintShooting,
      fallbackIcon: Icons.adjust_rounded,
    ),
    'snooker': SportVisualConfig(
      key: 'snooker',
      displayName: 'Snooker & Pool',
      gradientColors: [Color(0xFF14532D), Color(0xFF15803D)],
      accentColor: Color(0xFF4ADE80),
      emoji: '🎱',
      playerFormat: 'Cue Sport 1v1',
      environment: 'Baize Table',
      customPainter: _paintSnooker,
      fallbackIcon: Icons.sports_baseball_rounded,
    ),
    'golf': SportVisualConfig(
      key: 'golf',
      displayName: 'Golf',
      gradientColors: [Color(0xFF166534), Color(0xFF4ADE80)],
      accentColor: Color(0xFF86EFAC),
      emoji: '⛳',
      playerFormat: 'Stroke / Match Play',
      environment: '18-Hole Fairway',
      fallbackIcon: Icons.sports_golf_rounded,
    ),
    'gymnastics': SportVisualConfig(
      key: 'gymnastics',
      displayName: 'Gymnastics',
      gradientColors: [Color(0xFF831843), Color(0xFFEC4899)],
      accentColor: Color(0xFFF472B6),
      emoji: '🤸',
      playerFormat: 'Artistic & Rhythmic',
      environment: 'Gymnastics Arena',
      fallbackIcon: Icons.sports_gymnastics_rounded,
    ),
    'esports': SportVisualConfig(
      key: 'esports',
      displayName: 'Esports',
      gradientColors: [Color(0xFF312E81), Color(0xFF6366F1)],
      accentColor: Color(0xFF818CF8),
      emoji: '🎮',
      playerFormat: 'Team / Solo Battle',
      environment: 'Gaming Arena',
      fallbackIcon: Icons.sports_esports_rounded,
    ),
    'fitness': SportVisualConfig(
      key: 'fitness',
      displayName: 'Fitness & Gym',
      gradientColors: [Color(0xFF18181B), Color(0xFFE11D48)],
      accentColor: Color(0xFFFB7185),
      emoji: '🏋️',
      playerFormat: 'Strength & Cardio',
      environment: 'Fitness Center',
      fallbackIcon: Icons.fitness_center_rounded,
    ),
    'yoga': SportVisualConfig(
      key: 'yoga',
      displayName: 'Yoga',
      gradientColors: [Color(0xFF065F46), Color(0xFF34D399)],
      accentColor: Color(0xFF6EE7B7),
      emoji: '🧘',
      playerFormat: 'Mind & Body Hold',
      environment: 'Yoga Studio',
      fallbackIcon: Icons.self_improvement_rounded,
    ),
    'multi-sport': SportVisualConfig(
      key: 'multi-sport',
      displayName: 'Multi-Sport',
      gradientColors: [Color(0xFF1E40AF), Color(0xFF7C3AED)],
      accentColor: Color(0xFF818CF8),
      emoji: '🏟️',
      playerFormat: 'Multi-Discipline',
      environment: 'Sports Complex',
      fallbackIcon: Icons.stadium_rounded,
    ),
  };

  /// Retrieves sport visual config by slug or normalized name
  static SportVisualConfig getConfig(String? rawIdentifier) {
    if (rawIdentifier == null || rawIdentifier.trim().isEmpty) {
      return _registry['multi-sport']!;
    }
    final normalized = rawIdentifier
        .toLowerCase()
        .trim()
        .replaceAll(' ', '-')
        .replaceAll('_', '-');

    if (_registry.containsKey(normalized)) {
      return _registry[normalized]!;
    }

    // Secondary search for keywords
    for (final entry in _registry.entries) {
      if (normalized.contains(entry.key) || entry.key.contains(normalized)) {
        return entry.value;
      }
    }

    // Default fallback
    return SportVisualConfig(
      key: normalized,
      displayName: rawIdentifier,
      gradientColors: const [Color(0xFF1E293B), Color(0xFF334155)],
      accentColor: const Color(0xFF38BDF8),
      emoji: '🏅',
      playerFormat: 'Sports Game',
      environment: 'Sports Arena',
      fallbackIcon: Icons.sports_rounded,
    );
  }

  // --- CUSTOM VECTOR BADGES ---

  /// Archery: Authentic Olympic target with concentric circles (Gold, Red, Blue, White) and a crossed golden arrow
  static Widget _paintArchery(double size, Color accentColor) {
    return CustomPaint(
      size: Size(size, size),
      painter: _ArcheryPainter(),
    );
  }

  /// Table Tennis: High-detail red rubber paddle with wooden handle and white ball
  static Widget _paintTableTennis(double size, Color accentColor) {
    return CustomPaint(
      size: Size(size, size),
      painter: _TableTennisPainter(),
    );
  }

  /// Badminton: Shuttlecock with flared feathered cone and cork head
  static Widget _paintBadminton(double size, Color accentColor) {
    return CustomPaint(
      size: Size(size, size),
      painter: _BadmintonPainter(),
    );
  }

  /// Snooker: Authentic glossy 8-Ball with white circle & '8' numeral
  static Widget _paintSnooker(double size, Color accentColor) {
    return CustomPaint(
      size: Size(size, size),
      painter: _SnookerPainter(),
    );
  }

  /// Chess: Knight silhouette with royal crest
  static Widget _paintChess(double size, Color accentColor) {
    return CustomPaint(
      size: Size(size, size),
      painter: _ChessPainter(),
    );
  }

  /// Athletics: Olympic track lanes and golden speed lines
  static Widget _paintAthletics(double size, Color accentColor) {
    return CustomPaint(
      size: Size(size, size),
      painter: _AthleticsPainter(),
    );
  }

  /// Pickleball: Paddle with perforation holes and wiffle ball
  static Widget _paintPickleball(double size, Color accentColor) {
    return CustomPaint(
      size: Size(size, size),
      painter: _PickleballPainter(),
    );
  }

  /// Shooting: Precision crosshair target reticle
  static Widget _paintShooting(double size, Color accentColor) {
    return CustomPaint(
      size: Size(size, size),
      painter: _ShootingPainter(),
    );
  }
}

// -------------------------------------------------------------
// CUSTOM PAINTER IMPLEMENTATIONS
// -------------------------------------------------------------

class _ArcheryPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.48, size.height * 0.52);
    final maxR = size.width * 0.36;

    final rings = [
      (maxR, Colors.white.withAlpha(220)),
      (maxR * 0.75, const Color(0xFF2563EB)), // Blue
      (maxR * 0.52, const Color(0xFFDC2626)), // Red
      (maxR * 0.28, const Color(0xFFFBBF24)), // Gold Bullseye
    ];

    for (final ring in rings) {
      final paint = Paint()
        ..color = ring.$2
        ..style = PaintingStyle.fill;
      canvas.drawCircle(center, ring.$1, paint);

      final strokePaint = Paint()
        ..color = Colors.black.withAlpha(40)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0;
      canvas.drawCircle(center, ring.$1, strokePaint);
    }

    // Crossed Arrow
    final arrowPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = size.width * 0.05
      ..strokeCap = StrokeCap.round;

    final start = Offset(size.width * 0.15, size.height * 0.85);
    final end = Offset(size.width * 0.82, size.height * 0.18);
    canvas.drawLine(start, end, arrowPaint);

    // Arrowhead
    final headPath = Path();
    headPath.moveTo(end.dx, end.dy);
    headPath.lineTo(end.dx - size.width * 0.16, end.dy + size.height * 0.02);
    headPath.lineTo(end.dx - size.width * 0.02, end.dy + size.height * 0.16);
    headPath.close();

    final headPaint = Paint()
      ..color = const Color(0xFFFBBF24)
      ..style = PaintingStyle.fill;
    canvas.drawPath(headPath, headPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _TableTennisPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Handle
    final handlePaint = Paint()
      ..color = const Color(0xFFD97706)
      ..strokeWidth = size.width * 0.12
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(size.width * 0.25, size.height * 0.82),
      Offset(size.width * 0.44, size.height * 0.60),
      handlePaint,
    );

    // Paddle Rubber Face
    final paddleCenter = Offset(size.width * 0.54, size.height * 0.44);
    final paddlePaint = Paint()
      ..color = const Color(0xFFDC2626)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(paddleCenter, size.width * 0.28, paddlePaint);

    // Paddle Rim / Wood Edge
    final rimPaint = Paint()
      ..color = Colors.white.withAlpha(200)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawCircle(paddleCenter, size.width * 0.28, rimPaint);

    // White Ping-Pong Ball
    final ballCenter = Offset(size.width * 0.78, size.height * 0.28);
    final ballPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(ballCenter, size.width * 0.10, ballPaint);

    final ballShadow = Paint()
      ..color = Colors.orange.shade200
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawCircle(ballCenter, size.width * 0.10, ballShadow);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BadmintonPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.5);

    // Shuttlecock feathers (White flared cone)
    final path = Path();
    path.moveTo(center.dx - size.width * 0.22, center.dy - size.height * 0.22);
    path.lineTo(center.dx + size.width * 0.22, center.dy - size.height * 0.22);
    path.lineTo(center.dx + size.width * 0.08, center.dy + size.height * 0.18);
    path.lineTo(center.dx - size.width * 0.08, center.dy + size.height * 0.18);
    path.close();

    final featherPaint = Paint()
      ..color = Colors.white.withAlpha(230)
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, featherPaint);

    // Feather ribs
    final ribPaint = Paint()
      ..color = Colors.grey.shade400
      ..strokeWidth = 1.2;
    canvas.drawLine(
      Offset(center.dx - size.width * 0.08, center.dy - size.height * 0.22),
      Offset(center.dx - size.width * 0.03, center.dy + size.height * 0.18),
      ribPaint,
    );
    canvas.drawLine(
      Offset(center.dx + size.width * 0.08, center.dy - size.height * 0.22),
      Offset(center.dx + size.width * 0.03, center.dy + size.height * 0.18),
      ribPaint,
    );

    // Rounded Cork Head
    final corkCenter = Offset(center.dx, center.dy + size.height * 0.22);
    final corkPaint = Paint()
      ..color = const Color(0xFFFBBF24)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(corkCenter, size.width * 0.11, corkPaint);

    // Red cork collar band
    final bandPaint = Paint()
      ..color = const Color(0xFFDC2626)
      ..strokeWidth = 2.5;
    canvas.drawLine(
      Offset(center.dx - size.width * 0.09, center.dy + size.height * 0.16),
      Offset(center.dx + size.width * 0.09, center.dy + size.height * 0.16),
      bandPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SnookerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.5);
    final radius = size.width * 0.36;

    // Black 8-Ball
    final ballPaint = Paint()
      ..color = const Color(0xFF0F172A)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, ballPaint);

    // Gloss highlight
    final highlightPaint = Paint()
      ..color = Colors.white.withAlpha(60)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(center.dx - radius * 0.32, center.dy - radius * 0.32),
      radius * 0.25,
      highlightPaint,
    );

    // White disc
    final discPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius * 0.48, discPaint);

    // '8' Text
    final textPainter = TextPainter(
      text: TextSpan(
        text: '8',
        style: TextStyle(
          color: Colors.black,
          fontSize: size.width * 0.26,
          fontWeight: FontWeight.w900,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    textPainter.paint(
      canvas,
      Offset(
        center.dx - textPainter.width / 2,
        center.dy - textPainter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ChessPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final center = Offset(size.width * 0.5, size.height * 0.5);

    // Crown / Knight shape
    final path = Path();
    path.moveTo(center.dx - size.width * 0.25, center.dy + size.height * 0.32);
    path.lineTo(center.dx + size.width * 0.25, center.dy + size.height * 0.32);
    path.lineTo(center.dx + size.width * 0.20, center.dy + size.height * 0.18);
    path.lineTo(center.dx + size.width * 0.24, center.dy - size.height * 0.15);
    path.lineTo(center.dx + size.width * 0.08, center.dy - size.height * 0.02);
    path.lineTo(center.dx, center.dy - size.height * 0.30);
    path.lineTo(center.dx - size.width * 0.12, center.dy - size.height * 0.08);
    path.lineTo(center.dx - size.width * 0.24, center.dy - size.height * 0.20);
    path.lineTo(center.dx - size.width * 0.18, center.dy + size.height * 0.18);
    path.close();

    canvas.drawPath(path, paint);

    // Golden cross on top
    final crossPaint = Paint()
      ..color = const Color(0xFFFBBF24)
      ..strokeWidth = 2.0;
    canvas.drawLine(
      Offset(center.dx, center.dy - size.height * 0.38),
      Offset(center.dx, center.dy - size.height * 0.24),
      crossPaint,
    );
    canvas.drawLine(
      Offset(center.dx - size.width * 0.08, center.dy - size.height * 0.32),
      Offset(center.dx + size.width * 0.08, center.dy - size.height * 0.32),
      crossPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _AthleticsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.5);

    // Curved Track lanes
    final trackPaint = Paint()
      ..color = Colors.white.withAlpha(140)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    for (int i = 0; i < 3; i++) {
      final rect = Rect.fromCircle(
        center: Offset(center.dx, center.dy + size.height * 0.1),
        radius: size.width * (0.22 + i * 0.09),
      );
      canvas.drawArc(rect, math.pi * 0.85, math.pi * 0.7, false, trackPaint);
    }

    // Sprinter Silhouette in Motion
    final headCenter = Offset(center.dx + size.width * 0.08, center.dy - size.height * 0.22);
    final bodyPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(headCenter, size.width * 0.08, bodyPaint);

    final torsoPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = size.width * 0.08
      ..strokeCap = StrokeCap.round;

    // Torso forward lean
    canvas.drawLine(
      headCenter,
      Offset(center.dx - size.width * 0.08, center.dy + size.height * 0.05),
      torsoPaint,
    );

    // Front knee up & back leg driving
    final legPaint = Paint()
      ..color = const Color(0xFFFBBF24)
      ..strokeWidth = size.width * 0.06
      ..strokeCap = StrokeCap.round;

    // Front high knee
    canvas.drawLine(
      Offset(center.dx - size.width * 0.08, center.dy + size.height * 0.05),
      Offset(center.dx + size.width * 0.14, center.dy + size.height * 0.06),
      legPaint,
    );
    canvas.drawLine(
      Offset(center.dx + size.width * 0.14, center.dy + size.height * 0.06),
      Offset(center.dx + size.width * 0.10, center.dy + size.height * 0.28),
      legPaint,
    );

    // Back leg extension
    canvas.drawLine(
      Offset(center.dx - size.width * 0.08, center.dy + size.height * 0.05),
      Offset(center.dx - size.width * 0.24, center.dy + size.height * 0.22),
      legPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PickleballPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Paddle Face
    final paddleCenter = Offset(size.width * 0.48, size.height * 0.44);
    final paddleRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: paddleCenter,
        width: size.width * 0.48,
        height: size.height * 0.52,
      ),
      const Radius.circular(12),
    );

    final paddlePaint = Paint()
      ..color = const Color(0xFF84CC16)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(paddleRect, paddlePaint);

    // Handle
    final handlePaint = Paint()
      ..color = const Color(0xFF1E293B)
      ..strokeWidth = size.width * 0.10
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(size.width * 0.48, size.height * 0.68),
      Offset(size.width * 0.48, size.height * 0.88),
      handlePaint,
    );

    // Wiffle holes on paddle
    final holePaint = Paint()
      ..color = Colors.black.withAlpha(45)
      ..style = PaintingStyle.fill;

    for (int r = -1; r <= 1; r++) {
      for (int c = -1; c <= 1; c++) {
        canvas.drawCircle(
          Offset(paddleCenter.dx + c * 10, paddleCenter.dy + r * 10),
          2.5,
          holePaint,
        );
      }
    }

    // Yellow Ball
    final ballCenter = Offset(size.width * 0.78, size.height * 0.25);
    final ballPaint = Paint()
      ..color = const Color(0xFFFACC15)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(ballCenter, size.width * 0.12, ballPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ShootingPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.5);
    final r = size.width * 0.34;

    // Red Reticle Rings
    final ringPaint = Paint()
      ..color = const Color(0xFFEF4444)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawCircle(center, r, ringPaint);
    canvas.drawCircle(center, r * 0.60, ringPaint);

    // Bullseye dot
    final dotPaint = Paint()
      ..color = const Color(0xFFEF4444)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 4.0, dotPaint);

    // Crosshairs
    final linePaint = Paint()
      ..color = const Color(0xFFEF4444)
      ..strokeWidth = 1.8;
    canvas.drawLine(Offset(center.dx - r * 1.3, center.dy), Offset(center.dx - r * 0.3, center.dy), linePaint);
    canvas.drawLine(Offset(center.dx + r * 0.3, center.dy), Offset(center.dx + r * 1.3, center.dy), linePaint);
    canvas.drawLine(Offset(center.dx, center.dy - r * 1.3), Offset(center.dx, center.dy - r * 0.3), linePaint);
    canvas.drawLine(Offset(center.dx, center.dy + r * 0.3), Offset(center.dx, center.dy + r * 1.3), linePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Standalone visual logo widget for any sport in Playxera
class SportLogoWidget extends StatelessWidget {
  final String? sportSlug;
  final String? sportName;
  final double size;
  final bool isCircular;
  final bool showGlow;
  final bool showBorder;
  final bool transparentBackground;

  const SportLogoWidget({
    super.key,
    this.sportSlug,
    this.sportName,
    this.size = 54,
    this.isCircular = false,
    this.showGlow = true,
    this.showBorder = true,
    this.transparentBackground = false,
  });

  @override
  Widget build(BuildContext context) {
    final identifier = sportSlug ?? sportName ?? 'multi-sport';
    final config = SportVisualRegistry.getConfig(identifier);

    final imageWidget = SportImageResolver.buildSportImage(
      slugOrName: identifier,
      size: transparentBackground ? size : size * 0.76,
      fit: BoxFit.contain,
      fallback: config.customPainter != null
          ? config.customPainter!(size * 0.72, config.accentColor)
          : Icon(
              config.fallbackIcon ?? Icons.sports_rounded,
              size: size * 0.52,
              color: transparentBackground ? config.accentColor : Colors.white,
            ),
    );

    if (transparentBackground) {
      return SizedBox(
        width: size,
        height: size,
        child: Center(child: imageWidget),
      );
    }

    final borderRadius = isCircular
        ? BorderRadius.circular(size / 2)
        : BorderRadius.circular(size * 0.28);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        gradient: LinearGradient(
          colors: config.gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: showGlow
            ? [
                BoxShadow(
                  color: config.gradientColors.first.withAlpha(90),
                  blurRadius: size * 0.25,
                  spreadRadius: 1,
                  offset: Offset(0, size * 0.08),
                ),
              ]
            : null,
        border: showBorder
            ? Border.all(
                color: Colors.white.withAlpha(45),
                width: 1.2,
              )
            : null,
      ),
      child: Center(
        child: SizedBox(
          width: size * 0.76,
          height: size * 0.76,
          child: imageWidget,
        ),
      ),
    );
  }
}
