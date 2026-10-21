/// Small, deterministic helpers shared by the live-match scoring UI.
class LiveMatchScoringUtils {
  LiveMatchScoringUtils._();

  /// Maps server-provided sport labels to the canonical display name.
  static String normalizeSport(String raw) {
    final s = raw.toLowerCase().trim();
    if (s.contains('cricket')) return 'Cricket';
    if (s.contains('foot') || s.contains('soccer')) return 'Football';
    if (s.contains('basket')) return 'Basketball';
    if (s.contains('badminton')) return 'Badminton';
    if (s.contains('tennis')) return 'Tennis';
    if (s.contains('volley')) return 'Volleyball';
    if (s.contains('kabaddi')) return 'Kabaddi';
    if (s.contains('table') || s.contains('ping')) return 'Table Tennis';
    if (s.contains('hockey')) return 'Hockey';
    return 'Cricket';
  }

  /// Returns the emoji used to identify a sport in the scoring UI.
  static String sportEmoji(String sport) {
    final s = sport.toLowerCase();
    if (s.contains('cricket')) return '🏏';
    if (s.contains('foot') || s.contains('soccer')) return '⚽';
    if (s.contains('basket')) return '🏀';
    if (s.contains('badminton')) return '🏸';
    if (s.contains('tennis')) return '🎾';
    if (s.contains('volley')) return '🏐';
    if (s.contains('kabaddi')) return '🤼';
    if (s.contains('table') || s.contains('ping')) return '🏓';
    if (s.contains('hockey')) return '🏑';
    return '🎯';
  }
}
