import 'package:flutter/material.dart';

import '../../../../../core/localization/app_localizations.dart';
import '../../../../../core/widgets/player_avatar.dart';
class MatchScoringHeaderDesk extends StatelessWidget {
  final bool isOrganizer;
  final String sportName;
  final String homeTeamName;
  final String awayTeamName;
  final String? homeTeamLogo;
  final String? awayTeamLogo;
  final int homeScore;
  final int homeWickets;
  final String homeOvers;
  final int awayScore;
  final int awayWickets;
  final String awayOvers;
  final int? maxOvers;
  final bool isOverComplete;
  final String matchPeriod;
  final String dynamicMatchStatus;
  final ValueChanged<String> onSportSelected;

  const MatchScoringHeaderDesk({
    super.key,
    required this.isOrganizer,
    required this.sportName,
    required this.homeTeamName,
    required this.awayTeamName,
    this.homeTeamLogo,
    this.awayTeamLogo,
    required this.homeScore,
    required this.homeWickets,
    required this.homeOvers,
    required this.awayScore,
    required this.awayWickets,
    required this.awayOvers,
    this.maxOvers,
    this.isOverComplete = false,
    required this.matchPeriod,
    required this.dynamicMatchStatus,
    required this.onSportSelected,
  });

  String _getNormalizedSport(String raw) {
    final s = raw.toLowerCase().trim();
    if (s.contains('cricket')) return 'Cricket';
    if (s.contains('foot') || s.contains('soccer')) return 'Football';
    if (s.contains('hockey')) return 'Hockey';
    if (s.contains('basket')) return 'Basketball';
    if (s.contains('volley')) return 'Volleyball';
    if (s.contains('badminton')) return 'Badminton';
    if (s.contains('table') || s.contains('ping')) return 'Table Tennis';
    if (s.contains('tennis')) return 'Tennis';
    if (s.contains('kabaddi')) return 'Kabaddi';
    if (s.contains('box') ||
        s.contains('mma') ||
        s.contains('karate') ||
        s.contains('taekwondo') ||
        s.contains('wrestl') ||
        s.contains('combat')) {
      return 'Combat Sports';
    }
    if (s.contains('esport') ||
        s.contains('gaming') ||
        s.contains('bgmi') ||
        s.contains('valorant') ||
        s.contains('fifa')) {
      return 'Esports';
    }
    return 'General';
  }

  String _getSportEmoji(String sport) {
    final s = sport.toLowerCase();
    if (s.contains('cricket')) return '🏏';
    if (s.contains('foot') || s.contains('soccer')) return '⚽';
    if (s.contains('hockey')) return '🏑';
    if (s.contains('basket')) return '🏀';
    if (s.contains('volley')) return '🏐';
    if (s.contains('badminton')) return '🏸';
    if (s.contains('table') || s.contains('ping')) return '🏓';
    if (s.contains('tennis')) return '🎾';
    if (s.contains('kabaddi')) return '🤼';
    if (s.contains('box') ||
        s.contains('mma') ||
        s.contains('karate') ||
        s.contains('taekwondo') ||
        s.contains('combat')) {
      return '🥊';
    }
    if (s.contains('esport') || s.contains('gaming')) return '🎮';
    return '🎯';
  }

  @override
  Widget build(BuildContext context) {
    final normSport = _getNormalizedSport(sportName);
    final isCricket = normSport == 'Cricket';
    final isFootball = normSport == 'Football';
    final isBasketball = normSport == 'Basketball';
    final isBadmintonOrTennis = normSport == 'Badminton' ||
        normSport == 'Tennis' ||
        normSport == 'Volleyball' ||
        normSport == 'Table Tennis';

    return Card(
      color: Colors.blue.shade900,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isOrganizer
                      ? context.tr('OFFICIAL PLAYXERA SCORING DESK')
                      : context.tr('LIVE MATCH SCORECARD'),
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                    color: Colors.amber,
                    letterSpacing: 0.8,
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: onSportSelected,
                  color: const Color(0xFF1E293B),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(30),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.amber.withAlpha(90)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${_getSportEmoji(sportName)} $sportName',
                          style: const TextStyle(
                            color: Colors.amber,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.arrow_drop_down,
                            color: Colors.amber, size: 16),
                      ],
                    ),
                  ),
                  itemBuilder: (ctx) => [
                    'Cricket',
                    'Football',
                    'Hockey',
                    'Basketball',
                    'Volleyball',
                    'Badminton',
                    'Tennis',
                    'Table Tennis',
                    'Kabaddi',
                    'Combat Sports',
                    'Esports',
                    'General',
                  ]
                      .map((s) => PopupMenuItem(
                            value: s,
                            child: Text(
                              '${_getSportEmoji(s)} $s',
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 12),
                            ),
                          ))
                      .toList(),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      if ((homeTeamLogo ?? '').trim().isNotEmpty) ...[
                        PlayerAvatar(
                          name: homeTeamName,
                          imageUrl: homeTeamLogo,
                          radius: 18,
                        ),
                        const SizedBox(height: 4),
                      ],
                      Text(
                        homeTeamName,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isCricket ? '$homeScore/$homeWickets' : '$homeScore',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      if (isCricket)
                        Text(
                          (maxOvers != null && maxOvers! > 0)
                              ? context.tr('({homeOvers} / {maxOvers} ov)', {'homeOvers': '$homeOvers', 'maxOvers': '$maxOvers'})
                              : context.tr('({homeOvers} ov)', {'homeOvers': '$homeOvers'}),
                          style: const TextStyle(
                              fontSize: 11, color: Colors.white70),
                        )
                      else
                        Text(
                          isFootball
                              ? context.tr('Goals')
                              : (isBasketball
                                  ? 'Points'
                                  : (isBadmintonOrTennis
                                      ? 'Points'
                                      : 'Points')),
                          style: const TextStyle(
                              fontSize: 10, color: Colors.white60),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(
                    children: [
                      Text(
                        context.tr('VS'),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: Colors.amber,
                        ),
                      ),
                      if (!isCricket) ...[
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(25),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            matchPeriod,
                            style: const TextStyle(
                              fontSize: 9.5,
                              color: Colors.white70,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      if ((awayTeamLogo ?? '').trim().isNotEmpty) ...[
                        PlayerAvatar(
                          name: awayTeamName,
                          imageUrl: awayTeamLogo,
                          radius: 18,
                        ),
                        const SizedBox(height: 4),
                      ],
                      Text(
                        awayTeamName,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isCricket ? '$awayScore/$awayWickets' : '$awayScore',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      if (isCricket)
                        Text(
                          (maxOvers != null && maxOvers! > 0)
                              ? context.tr('({awayOvers} / {maxOvers} ov)', {'awayOvers': '$awayOvers', 'maxOvers': '$maxOvers'})
                              : context.tr('({awayOvers} ov)', {'awayOvers': '$awayOvers'}),
                          style: const TextStyle(
                              fontSize: 11, color: Colors.white70),
                        )
                      else
                        Text(
                          isFootball
                              ? context.tr('Goals')
                              : (isBasketball
                                  ? 'Points'
                                  : (isBadmintonOrTennis
                                      ? 'Points'
                                      : 'Points')),
                          style: const TextStyle(
                              fontSize: 10, color: Colors.white60),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            if (isCricket && isOverComplete) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.deepOrange.withAlpha(50),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.orangeAccent, width: 1.2),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle, color: Colors.orangeAccent, size: 15),
                    SizedBox(width: 6),
                    Text(
                      context.tr('COMPLETE OVER'),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        color: Colors.orangeAccent,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.amber.withAlpha(30),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                dynamicMatchStatus,
                style: const TextStyle(
                  fontSize: 11,
                  fontStyle: FontStyle.italic,
                  color: Colors.amberAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
