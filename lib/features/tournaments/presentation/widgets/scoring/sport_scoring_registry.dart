import 'package:flutter/material.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../core/localization/app_localizations.dart';
import 'multi_sport_scoring_panels.dart';

class SportScoringAction {
  final String label;
  final String? badge;
  final String eventType;
  final int eventValue;
  final bool highlighted;
  final Color? color;

  const SportScoringAction({
    required this.label,
    this.badge,
    required this.eventType,
    required this.eventValue,
    this.highlighted = false,
    this.color,
  });
}

class SportScoringSpec {
  final String id;
  final String displayName;
  final String emoji;
  final Color accentColor;
  final List<String> periods;
  final List<SportScoringAction> primaryActions;
  final List<SportScoringAction> secondaryActions;
  final String deductLabel;

  const SportScoringSpec({
    required this.id,
    required this.displayName,
    required this.emoji,
    required this.accentColor,
    required this.periods,
    required this.primaryActions,
    required this.secondaryActions,
    this.deductLabel = '-1 Point',
  });
}

/// Complete data-driven scoring panel registry for all Playxera sports.
/// Every sport uses event types supported by backend scoring.service.ts.
class SportScoringRegistry {
  static SportScoringSpec resolve(String rawSport) {
    final s = rawSport.toLowerCase().trim();

    if (s.contains('foot') || s.contains('soccer')) return _football;
    if (s.contains('hockey')) return _hockey;
    if (s.contains('basket')) return _basketball;
    if (s.contains('volley')) return _volleyball;
    if (s.contains('table') || s.contains('ping')) return _tableTennis;
    if (s.contains('badminton')) return _badminton;
    if (s.contains('pickle')) return _pickleball;
    if (s.contains('squash')) return _squash;
    if (s.contains('padel')) return _padel;
    if (s.contains('tennis')) return _tennis;
    if (s.contains('kabaddi')) return _kabaddi;
    if (s.contains('kho')) return _khoKho;
    if (s.contains('handball')) return _handball;
    if (s.contains('rugby')) return _rugby;
    if (s.contains('box')) return _boxing;
    if (s.contains('wrestl')) return _wrestling;
    if (s.contains('mma') ||
        s.contains('martial') ||
        s.contains('karate') ||
        s.contains('taekwondo') ||
        s.contains('combat')) {
      return _mma;
    }
    if (s.contains('archery')) return _archery;
    if (s.contains('shoot')) return _shooting;
    if (s.contains('swim')) return _swimming;
    if (s.contains('athletic') || s.contains('track')) return _athletics;
    if (s.contains('cycl')) return _cycling;
    if (s.contains('skat') || s.contains('roller')) return _skating;
    if (s.contains('golf')) return _golf;
    if (s.contains('snooker') || s.contains('billiard') || s.contains('pool')) {
      return _billiardSnooker;
    }
    if (s.contains('chess')) return _chess;
    if (s.contains('motor') || s.contains('kart') || s.contains('race')) {
      return _motorSport;
    }
    if (s.contains('esport') ||
        s.contains('gaming') ||
        s.contains('bgmi') ||
        s.contains('valorant') ||
        s.contains('fifa')) {
      return _esports;
    }
    if (s.contains('fitness') || s.contains('crossfit')) return _fitness;
    if (s.contains('yoga') || s.contains('wellness')) return _yoga;
    return _general(rawSport.trim().isEmpty ? 'General' : rawSport.trim());
  }

  static const _football = SportScoringSpec(
    id: 'football',
    displayName: 'Football',
    emoji: '⚽',
    accentColor: Color(0xFF16A34A),
    periods: ['1st Half', '2nd Half', 'ET 1', 'ET 2', 'Penalties'],
    primaryActions: [
      SportScoringAction(label: 'Goal', badge: '+1', eventType: 'GOAL', eventValue: 1, highlighted: true),
      SportScoringAction(label: 'Penalty', badge: '+1', eventType: 'PENALTY', eventValue: 1),
      SportScoringAction(label: 'Own Goal', badge: '+1', eventType: 'OWN_GOAL', eventValue: 1, color: Color(0xFFDC2626)),
    ],
    secondaryActions: [
      SportScoringAction(label: 'Yellow', eventType: 'YELLOW_CARD', eventValue: 0, color: Color(0xFFD97706)),
      SportScoringAction(label: 'Red', eventType: 'RED_CARD', eventValue: 0, color: Color(0xFFDC2626)),
      SportScoringAction(label: 'Corner', eventType: 'CORNER', eventValue: 0),
      SportScoringAction(label: 'Foul', eventType: 'FOUL', eventValue: 0),
      SportScoringAction(label: 'Sub', eventType: 'SUBSTITUTION', eventValue: 0),
    ],
    deductLabel: '-1 Goal',
  );

  static const _hockey = SportScoringSpec(
    id: 'hockey',
    displayName: 'Field Hockey',
    emoji: '🏑',
    accentColor: Color(0xFF0284C7),
    periods: ['Q1', 'Q2', 'Q3', 'Q4', 'Shootout'],
    primaryActions: [
      SportScoringAction(label: 'Field Goal', badge: '+1', eventType: 'FIELD_GOAL', eventValue: 1, highlighted: true),
      SportScoringAction(label: 'PC Goal', badge: '+1', eventType: 'PENALTY_CORNER_GOAL', eventValue: 1),
      SportScoringAction(label: 'Stroke', badge: '+1', eventType: 'PENALTY_STROKE', eventValue: 1),
      SportScoringAction(label: 'Shootout', badge: '+1', eventType: 'SHOOTOUT_GOAL', eventValue: 1),
    ],
    secondaryActions: [
      SportScoringAction(label: 'PC Earned', eventType: 'PENALTY_CORNER_EARNED', eventValue: 0),
      SportScoringAction(label: 'Green 2m', eventType: 'GREEN_CARD', eventValue: 0, color: Color(0xFF16A34A)),
      SportScoringAction(label: 'Yellow 5m', eventType: 'YELLOW_CARD', eventValue: 0, color: Color(0xFFD97706)),
      SportScoringAction(label: 'Red', eventType: 'RED_CARD', eventValue: 0, color: Color(0xFFDC2626)),
    ],
    deductLabel: '-1 Goal',
  );

  static const _basketball = SportScoringSpec(
    id: 'basketball',
    displayName: 'Basketball',
    emoji: '🏀',
    accentColor: Color(0xFFEA580C),
    periods: ['Q1', 'Q2', 'Q3', 'Q4', 'OT'],
    primaryActions: [
      SportScoringAction(label: 'Free Throw', badge: '+1', eventType: 'POINT_1', eventValue: 1),
      SportScoringAction(label: '2-Pointer', badge: '+2', eventType: 'POINT_2', eventValue: 2, highlighted: true),
      SportScoringAction(label: '3-Pointer', badge: '+3', eventType: 'POINT_3', eventValue: 3, highlighted: true),
    ],
    secondaryActions: [
      SportScoringAction(label: 'Foul', eventType: 'FOUL', eventValue: 0, color: Color(0xFFD97706)),
      SportScoringAction(label: 'Timeout', eventType: 'TIMEOUT', eventValue: 0),
    ],
    deductLabel: '-1 Pt',
  );

  static const _volleyball = SportScoringSpec(
    id: 'volleyball',
    displayName: 'Volleyball',
    emoji: '🏐',
    accentColor: Color(0xFF2563EB),
    periods: ['Set 1', 'Set 2', 'Set 3', 'Set 4', 'Set 5'],
    primaryActions: [
      SportScoringAction(label: 'Spike / Kill', badge: '+1', eventType: 'SPIKE_KILL', eventValue: 1, highlighted: true),
      SportScoringAction(label: 'Block', badge: '+1', eventType: 'BLOCK_POINT', eventValue: 1),
      SportScoringAction(label: 'Service Ace', badge: '+1', eventType: 'ACE', eventValue: 1),
      SportScoringAction(label: 'Set Won', badge: '+1', eventType: 'SET_WON', eventValue: 1, highlighted: true),
    ],
    secondaryActions: [
      SportScoringAction(label: 'Net Fault', eventType: 'FAULT', eventValue: 0, color: Color(0xFFDC2626)),
      SportScoringAction(label: 'Timeout', eventType: 'TIMEOUT', eventValue: 0),
    ],
  );

  static const _tableTennis = SportScoringSpec(
    id: 'table_tennis',
    displayName: 'Table Tennis',
    emoji: '🏓',
    accentColor: Color(0xFF0D9488),
    periods: ['Game 1', 'Game 2', 'Game 3', 'Game 4', 'Game 5'],
    primaryActions: [
      SportScoringAction(label: 'Point', badge: '+1', eventType: 'SCORE', eventValue: 1, highlighted: true),
      SportScoringAction(label: 'Ace', badge: '+1', eventType: 'ACE', eventValue: 1),
      SportScoringAction(label: 'Edge / Net', badge: '+1', eventType: 'EDGE_BALL', eventValue: 1),
      SportScoringAction(label: 'Game Won', badge: '+1', eventType: 'GAME_WON', eventValue: 1, highlighted: true),
    ],
    secondaryActions: [
      SportScoringAction(label: 'Error', eventType: 'FAULT', eventValue: 0, color: Color(0xFFDC2626)),
      SportScoringAction(label: 'Timeout', eventType: 'TIMEOUT', eventValue: 0),
    ],
  );

  static const _badminton = SportScoringSpec(
    id: 'badminton',
    displayName: 'Badminton',
    emoji: '🏸',
    accentColor: Color(0xFF16A34A),
    periods: ['Game 1', 'Game 2', 'Game 3'],
    primaryActions: [
      SportScoringAction(label: 'Point', badge: '+1', eventType: 'SCORE', eventValue: 1, highlighted: true),
      SportScoringAction(label: 'Smash', badge: '+1', eventType: 'SMASH', eventValue: 1),
      SportScoringAction(label: 'Ace', badge: '+1', eventType: 'ACE', eventValue: 1),
      SportScoringAction(label: 'Game Won', badge: '+1', eventType: 'GAME_WON', eventValue: 1, highlighted: true),
    ],
    secondaryActions: [
      SportScoringAction(label: 'Out / Fault', eventType: 'FAULT', eventValue: 0, color: Color(0xFFDC2626)),
      SportScoringAction(label: 'Timeout', eventType: 'TIMEOUT', eventValue: 0),
    ],
  );

  static const _tennis = SportScoringSpec(
    id: 'tennis',
    displayName: 'Tennis',
    emoji: '🎾',
    accentColor: Color(0xFF65A30D),
    periods: ['Set 1', 'Set 2', 'Set 3', 'Set 4', 'Set 5'],
    primaryActions: [
      SportScoringAction(label: 'Point', badge: '+1', eventType: 'SCORE', eventValue: 1, highlighted: true),
      SportScoringAction(label: 'Ace', badge: '+1', eventType: 'ACE', eventValue: 1),
      SportScoringAction(label: 'Winner', badge: '+1', eventType: 'WINNER', eventValue: 1),
      SportScoringAction(label: 'Set Won', badge: '+1', eventType: 'SET_WON', eventValue: 1, highlighted: true),
    ],
    secondaryActions: [
      SportScoringAction(label: 'Double Fault', eventType: 'FAULT', eventValue: 0, color: Color(0xFFDC2626)),
      SportScoringAction(label: 'Game Won', eventType: 'GAME_WON', eventValue: 1),
    ],
  );

  static const _pickleball = SportScoringSpec(
    id: 'pickleball',
    displayName: 'Pickleball',
    emoji: '🏓',
    accentColor: Color(0xFF0891B2),
    periods: ['Game 1', 'Game 2', 'Game 3'],
    primaryActions: [
      SportScoringAction(label: 'Rally Pt', badge: '+1', eventType: 'SCORE', eventValue: 1, highlighted: true),
      SportScoringAction(label: 'Serve Ace', badge: '+1', eventType: 'ACE', eventValue: 1),
      SportScoringAction(label: 'Game Won', badge: '+1', eventType: 'GAME_WON', eventValue: 1, highlighted: true),
    ],
    secondaryActions: [
      SportScoringAction(label: 'Kitchen Fault', eventType: 'FAULT', eventValue: 0, color: Color(0xFFDC2626)),
      SportScoringAction(label: 'Timeout', eventType: 'TIMEOUT', eventValue: 0),
    ],
  );

  static const _squash = SportScoringSpec(
    id: 'squash',
    displayName: 'Squash',
    emoji: '🎾',
    accentColor: Color(0xFF4F46E5),
    periods: ['Game 1', 'Game 2', 'Game 3', 'Game 4', 'Game 5'],
    primaryActions: [
      SportScoringAction(label: 'Point', badge: '+1', eventType: 'SCORE', eventValue: 1, highlighted: true),
      SportScoringAction(label: 'Stroke Pt', badge: '+1', eventType: 'WINNER', eventValue: 1),
      SportScoringAction(label: 'Game Won', badge: '+1', eventType: 'GAME_WON', eventValue: 1, highlighted: true),
    ],
    secondaryActions: [
      SportScoringAction(label: 'Let', eventType: 'FAULT', eventValue: 0),
      SportScoringAction(label: 'Tin / Out', eventType: 'FAULT', eventValue: 0, color: Color(0xFFDC2626)),
      SportScoringAction(label: 'Timeout', eventType: 'TIMEOUT', eventValue: 0),
    ],
  );

  static const _padel = SportScoringSpec(
    id: 'padel',
    displayName: 'Padel',
    emoji: '🎾',
    accentColor: Color(0xFF0EA5E9),
    periods: ['Set 1', 'Set 2', 'Set 3'],
    primaryActions: [
      SportScoringAction(label: 'Point', badge: '+1', eventType: 'SCORE', eventValue: 1, highlighted: true),
      SportScoringAction(label: 'Smash', badge: '+1', eventType: 'SMASH', eventValue: 1),
      SportScoringAction(label: 'Game Won', badge: '+1', eventType: 'GAME_WON', eventValue: 1),
      SportScoringAction(label: 'Set Won', badge: '+1', eventType: 'SET_WON', eventValue: 1, highlighted: true),
    ],
    secondaryActions: [
      SportScoringAction(label: 'Fault', eventType: 'FAULT', eventValue: 0, color: Color(0xFFDC2626)),
      SportScoringAction(label: 'Timeout', eventType: 'TIMEOUT', eventValue: 0),
    ],
  );

  static const _kabaddi = SportScoringSpec(
    id: 'kabaddi',
    displayName: 'Kabaddi',
    emoji: '🤼',
    accentColor: Color(0xFFEA580C),
    periods: ['1st Half', '2nd Half', 'Extra Time'],
    primaryActions: [
      SportScoringAction(label: 'Touch Pt', badge: '+1', eventType: 'TOUCH', eventValue: 1, highlighted: true),
      SportScoringAction(label: 'Bonus Pt', badge: '+1', eventType: 'BONUS', eventValue: 1),
      SportScoringAction(label: 'Super Raid', badge: '+3', eventType: 'SUPER_RAID', eventValue: 3, highlighted: true),
      SportScoringAction(label: 'Tackle', badge: '+1', eventType: 'TACKLE', eventValue: 1),
      SportScoringAction(label: 'Super Tackle', badge: '+2', eventType: 'SUPER_TACKLE', eventValue: 2),
      SportScoringAction(label: 'All-Out', badge: '+2', eventType: 'SCORE', eventValue: 2),
    ],
    secondaryActions: [
      SportScoringAction(label: 'Timeout', eventType: 'TIMEOUT', eventValue: 0),
      SportScoringAction(label: 'Warning', eventType: 'FOUL', eventValue: 0, color: Color(0xFFD97706)),
    ],
    deductLabel: '-1 Pt',
  );

  static const _khoKho = SportScoringSpec(
    id: 'kho_kho',
    displayName: 'Kho-Kho',
    emoji: '🏃',
    accentColor: Color(0xFF059669),
    periods: ['Inning 1', 'Inning 2', 'Turn 1', 'Turn 2'],
    primaryActions: [
      SportScoringAction(label: 'Tag Out', badge: '+1', eventType: 'SCORE', eventValue: 1, highlighted: true),
      SportScoringAction(label: 'Dive Out', badge: '+1', eventType: 'SCORE', eventValue: 1),
      SportScoringAction(label: 'Out Bounds', badge: '+1', eventType: 'SCORE', eventValue: 1),
    ],
    secondaryActions: [
      SportScoringAction(label: 'Foul', eventType: 'FOUL', eventValue: 0, color: Color(0xFFD97706)),
      SportScoringAction(label: 'Timeout', eventType: 'TIMEOUT', eventValue: 0),
    ],
  );

  static const _handball = SportScoringSpec(
    id: 'handball',
    displayName: 'Handball',
    emoji: '🤾',
    accentColor: Color(0xFF2563EB),
    periods: ['1st Half', '2nd Half', 'OT'],
    primaryActions: [
      SportScoringAction(label: 'Goal', badge: '+1', eventType: 'GOAL', eventValue: 1, highlighted: true),
      SportScoringAction(label: '7m Penalty', badge: '+1', eventType: 'PENALTY', eventValue: 1),
      SportScoringAction(label: 'Fast Break', badge: '+1', eventType: 'SCORE', eventValue: 1),
    ],
    secondaryActions: [
      SportScoringAction(label: '2m Susp.', eventType: 'FOUL', eventValue: 0, color: Color(0xFFD97706)),
      SportScoringAction(label: 'Yellow', eventType: 'YELLOW_CARD', eventValue: 0, color: Color(0xFFD97706)),
      SportScoringAction(label: 'Red', eventType: 'RED_CARD', eventValue: 0, color: Color(0xFFDC2626)),
      SportScoringAction(label: 'Timeout', eventType: 'TIMEOUT', eventValue: 0),
    ],
    deductLabel: '-1 Goal',
  );

  static const _rugby = SportScoringSpec(
    id: 'rugby',
    displayName: 'Rugby',
    emoji: '🏉',
    accentColor: Color(0xFF15803D),
    periods: ['1st Half', '2nd Half', 'Extra Time'],
    primaryActions: [
      SportScoringAction(label: 'Try', badge: '+5', eventType: 'TRY', eventValue: 5, highlighted: true),
      SportScoringAction(label: 'Conversion', badge: '+2', eventType: 'SCORE', eventValue: 2),
      SportScoringAction(label: 'Pen. Kick', badge: '+3', eventType: 'SCORE', eventValue: 3),
      SportScoringAction(label: 'Drop Goal', badge: '+3', eventType: 'DROP', eventValue: 3),
    ],
    secondaryActions: [
      SportScoringAction(label: 'Yellow', eventType: 'YELLOW_CARD', eventValue: 0, color: Color(0xFFD97706)),
      SportScoringAction(label: 'Red', eventType: 'RED_CARD', eventValue: 0, color: Color(0xFFDC2626)),
      SportScoringAction(label: 'Knock-on', eventType: 'FOUL', eventValue: 0),
    ],
  );

  static const _boxing = SportScoringSpec(
    id: 'boxing',
    displayName: 'Boxing',
    emoji: '🥊',
    accentColor: Color(0xFFDC2626),
    periods: ['Round 1', 'Round 2', 'Round 3', 'Round 4', 'Round 5'],
    primaryActions: [
      SportScoringAction(label: 'Punch', badge: '+1', eventType: 'STRIKE', eventValue: 1, highlighted: true),
      SportScoringAction(label: 'Power Shot', badge: '+2', eventType: 'KICK_STRIKE', eventValue: 2),
      SportScoringAction(label: 'Knockdown', badge: '+1', eventType: 'KNOCKDOWN', eventValue: 1, highlighted: true),
    ],
    secondaryActions: [
      SportScoringAction(label: 'Warning', eventType: 'FOUL', eventValue: 0, color: Color(0xFFD97706)),
      SportScoringAction(label: 'Timeout', eventType: 'TIMEOUT', eventValue: 0),
    ],
  );

  static const _wrestling = SportScoringSpec(
    id: 'wrestling',
    displayName: 'Wrestling',
    emoji: '🤼',
    accentColor: Color(0xFFB45309),
    periods: ['Period 1', 'Period 2', 'OT'],
    primaryActions: [
      SportScoringAction(label: 'Escape', badge: '+1', eventType: 'SCORE', eventValue: 1),
      SportScoringAction(label: 'Takedown', badge: '+2', eventType: 'TAKEDOWN', eventValue: 2, highlighted: true),
      SportScoringAction(label: 'Exposure', badge: '+2', eventType: 'SCORE', eventValue: 2),
      SportScoringAction(label: 'Big Throw', badge: '+4', eventType: 'SCORE', eventValue: 4, highlighted: true),
    ],
    secondaryActions: [
      SportScoringAction(label: 'Passivity', eventType: 'FOUL', eventValue: 0, color: Color(0xFFD97706)),
      SportScoringAction(label: 'Timeout', eventType: 'TIMEOUT', eventValue: 0),
    ],
  );

  static const _mma = SportScoringSpec(
    id: 'mma',
    displayName: 'MMA / Martial Arts',
    emoji: '🥋',
    accentColor: Color(0xFF991B1B),
    periods: ['Round 1', 'Round 2', 'Round 3', 'Round 4', 'Round 5'],
    primaryActions: [
      SportScoringAction(label: 'Strike', badge: '+1', eventType: 'STRIKE', eventValue: 1),
      SportScoringAction(label: 'High Kick', badge: '+2', eventType: 'KICK_STRIKE', eventValue: 2),
      SportScoringAction(label: 'Takedown', badge: '+2', eventType: 'TAKEDOWN', eventValue: 2, highlighted: true),
      SportScoringAction(label: 'Knockdown', badge: '+1', eventType: 'KNOCKDOWN', eventValue: 1, highlighted: true),
    ],
    secondaryActions: [
      SportScoringAction(label: 'Foul', eventType: 'FOUL', eventValue: 0, color: Color(0xFFD97706)),
      SportScoringAction(label: 'Timeout', eventType: 'TIMEOUT', eventValue: 0),
    ],
  );

  static const _archery = SportScoringSpec(
    id: 'archery',
    displayName: 'Archery',
    emoji: '🏹',
    accentColor: Color(0xFF15803D),
    periods: ['End 1', 'End 2', 'End 3', 'End 4', 'Shoot-off'],
    primaryActions: [
      SportScoringAction(label: 'Bullseye', badge: '+10', eventType: 'SCORE', eventValue: 10, highlighted: true),
      SportScoringAction(label: 'Ring 9', badge: '+9', eventType: 'SCORE', eventValue: 9),
      SportScoringAction(label: 'Ring 8', badge: '+8', eventType: 'SCORE', eventValue: 8),
      SportScoringAction(label: 'Ring 7', badge: '+7', eventType: 'SCORE', eventValue: 7),
      SportScoringAction(label: 'Ring 6', badge: '+6', eventType: 'SCORE', eventValue: 6),
      SportScoringAction(label: 'Ring 5', badge: '+5', eventType: 'SCORE', eventValue: 5),
    ],
    secondaryActions: [
      SportScoringAction(label: 'Miss (0)', eventType: 'FOUL', eventValue: 0, color: Color(0xFFDC2626)),
    ],
  );

  static const _shooting = SportScoringSpec(
    id: 'shooting',
    displayName: 'Shooting',
    emoji: '🎯',
    accentColor: Color(0xFF334155),
    periods: ['Series 1', 'Series 2', 'Series 3', 'Final'],
    primaryActions: [
      SportScoringAction(label: 'Inner 10', badge: '+10', eventType: 'SCORE', eventValue: 10, highlighted: true),
      SportScoringAction(label: 'Ring 9', badge: '+9', eventType: 'SCORE', eventValue: 9),
      SportScoringAction(label: 'Ring 8', badge: '+8', eventType: 'SCORE', eventValue: 8),
      SportScoringAction(label: 'Ring 7', badge: '+7', eventType: 'SCORE', eventValue: 7),
      SportScoringAction(label: 'Ring 6', badge: '+6', eventType: 'SCORE', eventValue: 6),
      SportScoringAction(label: 'Ring 5', badge: '+5', eventType: 'SCORE', eventValue: 5),
    ],
    secondaryActions: [
      SportScoringAction(label: 'Miss (0)', eventType: 'FOUL', eventValue: 0, color: Color(0xFFDC2626)),
      SportScoringAction(label: 'Timeout', eventType: 'TIMEOUT', eventValue: 0),
    ],
  );

  static const _swimming = SportScoringSpec(
    id: 'swimming',
    displayName: 'Swimming',
    emoji: '🏊',
    accentColor: Color(0xFF0284C7),
    periods: ['Heat', 'Semi-Final', 'Final'],
    primaryActions: [
      SportScoringAction(label: 'Lap', badge: '+1', eventType: 'SCORE', eventValue: 1, highlighted: true),
      SportScoringAction(label: '1st Place', badge: '+5', eventType: 'SCORE', eventValue: 5, highlighted: true),
      SportScoringAction(label: 'PB Bonus', badge: '+2', eventType: 'SCORE', eventValue: 2),
    ],
    secondaryActions: [
      SportScoringAction(label: 'False Start', eventType: 'FOUL', eventValue: 0, color: Color(0xFFDC2626)),
    ],
  );

  static const _athletics = SportScoringSpec(
    id: 'athletics',
    displayName: 'Athletics & Track',
    emoji: '🏃',
    accentColor: Color(0xFFEA580C),
    periods: ['Heat', 'Semi-Final', 'Final'],
    primaryActions: [
      SportScoringAction(label: '1st Place', badge: '+5', eventType: 'SCORE', eventValue: 5, highlighted: true),
      SportScoringAction(label: '2nd Place', badge: '+3', eventType: 'SCORE', eventValue: 3),
      SportScoringAction(label: '3rd Place', badge: '+1', eventType: 'SCORE', eventValue: 1),
    ],
    secondaryActions: [
      SportScoringAction(label: 'PB Bonus', eventType: 'SCORE', eventValue: 2),
      SportScoringAction(label: 'Foul / DQ', eventType: 'FOUL', eventValue: 0, color: Color(0xFFDC2626)),
    ],
  );

  static const _cycling = SportScoringSpec(
    id: 'cycling',
    displayName: 'Cycling',
    emoji: '🚴',
    accentColor: Color(0xFF0D9488),
    periods: ['Stage 1', 'Stage 2', 'Sprint', 'Final'],
    primaryActions: [
      SportScoringAction(label: 'Checkpoint', badge: '+1', eventType: 'SCORE', eventValue: 1),
      SportScoringAction(label: 'KOM / Lap', badge: '+3', eventType: 'SCORE', eventValue: 3),
      SportScoringAction(label: 'Sprint Win', badge: '+5', eventType: 'SCORE', eventValue: 5, highlighted: true),
    ],
    secondaryActions: [
      SportScoringAction(label: 'Penalty', eventType: 'FOUL', eventValue: 0, color: Color(0xFFDC2626)),
    ],
  );

  static const _skating = SportScoringSpec(
    id: 'skating',
    displayName: 'Skating',
    emoji: '⛸️',
    accentColor: Color(0xFF6366F1),
    periods: ['Heat', 'Semi-Final', 'Final'],
    primaryActions: [
      SportScoringAction(label: 'Lap', badge: '+1', eventType: 'SCORE', eventValue: 1),
      SportScoringAction(label: 'Gate Pass', badge: '+2', eventType: 'SCORE', eventValue: 2),
      SportScoringAction(label: 'Trick Score', badge: '+3', eventType: 'SCORE', eventValue: 3, highlighted: true),
    ],
    secondaryActions: [
      SportScoringAction(label: 'Fall / Foul', eventType: 'FOUL', eventValue: 0, color: Color(0xFFDC2626)),
    ],
  );

  static const _golf = SportScoringSpec(
    id: 'golf',
    displayName: 'Golf',
    emoji: '⛳',
    accentColor: Color(0xFF16A34A),
    periods: ['Front 9', 'Back 9', 'Playoff'],
    primaryActions: [
      SportScoringAction(label: 'Par', badge: '+1', eventType: 'SCORE', eventValue: 1),
      SportScoringAction(label: 'Birdie', badge: '+2', eventType: 'SCORE', eventValue: 2, highlighted: true),
      SportScoringAction(label: 'Eagle', badge: '+3', eventType: 'SCORE', eventValue: 3, highlighted: true),
    ],
    secondaryActions: [
      SportScoringAction(label: 'Bogey', eventType: 'FOUL', eventValue: 0, color: Color(0xFFD97706)),
      SportScoringAction(label: 'Hazard', eventType: 'FOUL', eventValue: 0, color: Color(0xFFDC2626)),
    ],
  );

  static const _billiardSnooker = SportScoringSpec(
    id: 'snooker',
    displayName: 'Billiard & Snooker',
    emoji: '🎱',
    accentColor: Color(0xFF15803D),
    periods: ['Frame 1', 'Frame 2', 'Frame 3', 'Frame 4', 'Frame 5'],
    primaryActions: [
      SportScoringAction(label: 'Red', badge: '+1', eventType: 'SCORE', eventValue: 1, color: Color(0xFFDC2626)),
      SportScoringAction(label: 'Yellow', badge: '+2', eventType: 'SCORE', eventValue: 2, color: Color(0xFFCA8A04)),
      SportScoringAction(label: 'Green', badge: '+3', eventType: 'SCORE', eventValue: 3, highlighted: true),
      SportScoringAction(label: 'Blue', badge: '+5', eventType: 'SCORE', eventValue: 5, color: Color(0xFF2563EB)),
      SportScoringAction(label: 'Pink', badge: '+6', eventType: 'SCORE', eventValue: 6, color: Color(0xFFDB2777)),
      SportScoringAction(label: 'Black', badge: '+7', eventType: 'SCORE', eventValue: 7, color: Color(0xFF0F172A)),
    ],
    secondaryActions: [
      SportScoringAction(label: 'Brown (+4)', eventType: 'SCORE', eventValue: 4),
      SportScoringAction(label: 'Foul', eventType: 'FOUL', eventValue: 0, color: Color(0xFFDC2626)),
    ],
  );

  static const _chess = SportScoringSpec(
    id: 'chess',
    displayName: 'Chess',
    emoji: '♟️',
    accentColor: Color(0xFF334155),
    periods: ['Game 1', 'Game 2', 'Game 3', 'Tiebreak'],
    primaryActions: [
      SportScoringAction(label: 'Capture', badge: '+1', eventType: 'SCORE', eventValue: 1),
      SportScoringAction(label: 'Check', badge: '+1', eventType: 'SCORE', eventValue: 1),
      SportScoringAction(label: 'Game Win', badge: '+1', eventType: 'GAME_WON', eventValue: 1, highlighted: true),
    ],
    secondaryActions: [
      SportScoringAction(label: 'Draw', eventType: 'TIMEOUT', eventValue: 0),
      SportScoringAction(label: 'Blunder', eventType: 'FOUL', eventValue: 0, color: Color(0xFFD97706)),
    ],
  );

  static const _motorSport = SportScoringSpec(
    id: 'motor_sport',
    displayName: 'Motor Sport',
    emoji: '🏎️',
    accentColor: Color(0xFFDC2626),
    periods: ['Practice', 'Quali', 'Race'],
    primaryActions: [
      SportScoringAction(label: 'Overtake', badge: '+1', eventType: 'SCORE', eventValue: 1),
      SportScoringAction(label: 'Fastest Lap', badge: '+2', eventType: 'SCORE', eventValue: 2, highlighted: true),
      SportScoringAction(label: 'Race Win', badge: '+5', eventType: 'SCORE', eventValue: 5, highlighted: true),
    ],
    secondaryActions: [
      SportScoringAction(label: 'Pit Stop', eventType: 'TIMEOUT', eventValue: 0),
      SportScoringAction(label: 'Penalty', eventType: 'FOUL', eventValue: 0, color: Color(0xFFD97706)),
    ],
  );

  static const _esports = SportScoringSpec(
    id: 'esports',
    displayName: 'Esports & Gaming',
    emoji: '🎮',
    accentColor: Color(0xFF7C3AED),
    periods: ['Map 1', 'Map 2', 'Map 3', 'Map 4', 'Map 5'],
    primaryActions: [
      SportScoringAction(label: 'Round Won', badge: '+1', eventType: 'ROUND_WON', eventValue: 1, highlighted: true),
      SportScoringAction(label: 'Kill / Frag', badge: '+1', eventType: 'KILL_FRAG', eventValue: 1),
      SportScoringAction(label: 'Objective', badge: '+1', eventType: 'OBJECTIVE', eventValue: 1),
      SportScoringAction(label: 'Placement', badge: '+1', eventType: 'PLACEMENT_POINT', eventValue: 1),
      SportScoringAction(label: 'Map Won', badge: '+1', eventType: 'MAP_WON', eventValue: 1, highlighted: true),
    ],
    secondaryActions: [
      SportScoringAction(label: 'Timeout', eventType: 'TIMEOUT', eventValue: 0),
    ],
  );

  static const _fitness = SportScoringSpec(
    id: 'fitness',
    displayName: 'Fitness & Crossfit',
    emoji: '🏋️',
    accentColor: Color(0xFF0F766E),
    periods: ['WOD 1', 'WOD 2', 'WOD 3', 'Final'],
    primaryActions: [
      SportScoringAction(label: 'Rep', badge: '+1', eventType: 'SCORE', eventValue: 1),
      SportScoringAction(label: 'Bonus', badge: '+2', eventType: 'SCORE', eventValue: 2),
      SportScoringAction(label: 'Round Done', badge: '+5', eventType: 'ROUND_WON', eventValue: 5, highlighted: true),
    ],
    secondaryActions: [
      SportScoringAction(label: 'No-Rep', eventType: 'FOUL', eventValue: 0, color: Color(0xFFDC2626)),
      SportScoringAction(label: 'Rest', eventType: 'TIMEOUT', eventValue: 0),
    ],
  );

  static const _yoga = SportScoringSpec(
    id: 'yoga',
    displayName: 'Yoga & Wellness',
    emoji: '🧘',
    accentColor: Color(0xFF059669),
    periods: ['Round 1', 'Round 2', 'Round 3', 'Final'],
    primaryActions: [
      SportScoringAction(label: 'Flow', badge: '+1', eventType: 'SCORE', eventValue: 1),
      SportScoringAction(label: 'Hold Bonus', badge: '+2', eventType: 'SCORE', eventValue: 2),
      SportScoringAction(label: 'Alignment', badge: '+3', eventType: 'SCORE', eventValue: 3),
      SportScoringAction(label: 'Asana 10/10', badge: '+5', eventType: 'SCORE', eventValue: 5, highlighted: true),
    ],
    secondaryActions: [
      SportScoringAction(label: 'Deduction', eventType: 'FOUL', eventValue: 0, color: Color(0xFFD97706)),
    ],
  );

  static SportScoringSpec _general(String name) => SportScoringSpec(
        id: 'general',
        displayName: name,
        emoji: '🎯',
        accentColor: AppColors.primary,
        periods: const ['Period 1', 'Period 2', 'Period 3', 'Final'],
        primaryActions: const [
          SportScoringAction(label: 'Point', badge: '+1', eventType: 'SCORE', eventValue: 1, highlighted: true),
          SportScoringAction(label: 'Points', badge: '+2', eventType: 'SCORE', eventValue: 2),
          SportScoringAction(label: 'Bonus', badge: '+3', eventType: 'SCORE', eventValue: 3),
        ],
        secondaryActions: const [
          SportScoringAction(label: 'Foul / Warning', eventType: 'FOUL', eventValue: 0, color: Color(0xFFD97706)),
          SportScoringAction(label: 'Timeout', eventType: 'TIMEOUT', eventValue: 0),
        ],
      );
}

/// Clean, tactile, sport-specific scoring panel used for all non-Cricket sports.
class TailoredSportScoringPanel extends StatelessWidget {
  final SportScoringSpec spec;
  final bool isOrganizer;
  final bool isHomeTeamSelected;
  final String homeTeamName;
  final String awayTeamName;
  final String homeTeamId;
  final String awayTeamId;
  final List<Map<String, dynamic>> registeredPlayers;
  final String? selectedScorerId;
  final String matchPeriod;
  final ValueChanged<bool> onTeamSelected;
  final ValueChanged<String> onPeriodChanged;
  final ValueChanged<String?> onScorerChanged;
  final void Function({required String eventType, required int eventValue})
      onSendScoringEvent;
  final VoidCallback onUndoLastEvent;

  const TailoredSportScoringPanel({
    super.key,
    required this.spec,
    required this.isOrganizer,
    required this.isHomeTeamSelected,
    required this.homeTeamName,
    required this.awayTeamName,
    required this.homeTeamId,
    required this.awayTeamId,
    required this.registeredPlayers,
    required this.selectedScorerId,
    required this.matchPeriod,
    required this.onTeamSelected,
    required this.onPeriodChanged,
    required this.onScorerChanged,
    required this.onSendScoringEvent,
    required this.onUndoLastEvent,
  });

  Widget _buildPrimaryTile(
    BuildContext context,
    SportScoringAction action,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tileColor = action.color ??
        (action.highlighted
            ? const Color(0xFF16A34A)
            : (isDark ? const Color(0xFF1E293B) : Colors.white));
    final isFilled = action.color != null || action.highlighted;
    final fgColor = isFilled
        ? Colors.white
        : (isDark ? Colors.white : const Color(0xFF0F172A));
    final borderColor = isFilled
        ? tileColor
        : (isDark ? Colors.white24 : const Color(0xFFE2E8F0));

    return Material(
      color: tileColor,
      elevation: isFilled ? 2 : 1,
      shadowColor: isFilled ? tileColor.withAlpha(65) : Colors.black.withAlpha(18),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => onSendScoringEvent(
          eventType: action.eventType,
          eventValue: action.eventValue,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: borderColor, width: 1.3),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (action.badge != null)
                Text(
                  action.badge!,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: fgColor,
                    height: 1.05,
                  ),
                ),
              const SizedBox(height: 3),
              Text(
                context.tr(action.label),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: fgColor.withAlpha(isFilled ? 235 : 190),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!isOrganizer) {
      return const SizedBox.shrink();
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeTeamName = isHomeTeamSelected ? homeTeamName : awayTeamName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Active Team Selector
        ActiveTeamSelector(
          isHomeTeamSelected: isHomeTeamSelected,
          homeTeamName: homeTeamName,
          awayTeamName: awayTeamName,
          onTeamSelected: onTeamSelected,
        ),
        const SizedBox(height: 12),

        // 2. Attributed Player Selector
        ActivePlayerScorerSelector(
          registeredPlayers: registeredPlayers,
          isHomeTeamSelected: isHomeTeamSelected,
          homeTeamId: homeTeamId,
          awayTeamId: awayTeamId,
          selectedScorerId: selectedScorerId,
          onScorerChanged: onScorerChanged,
        ),
        const SizedBox(height: 14),

        // 3. Period / Set / Round / Map Chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: spec.periods.map((period) {
              final selected = matchPeriod == period;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    context.tr(period),
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: selected
                          ? Colors.white
                          : (isDark ? Colors.white70 : const Color(0xFF334155)),
                    ),
                  ),
                  selected: selected,
                  selectedColor: spec.accentColor,
                  backgroundColor:
                      isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                  side: BorderSide.none,
                  onSelected: (_) => onPeriodChanged(period),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 12),

        // 4. Clean Tactile Action Grid
        Text(
          '${spec.emoji} ${spec.displayName} · $activeTeamName',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: spec.primaryActions.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: spec.primaryActions.length <= 2 ? 2 : 3,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            mainAxisExtent: 70,
          ),
          itemBuilder: (_, idx) =>
              _buildPrimaryTile(context, spec.primaryActions[idx]),
        ),

        // 5. Secondary Sport-Specific Controls (Cards, Fouls, Timeouts, etc.)
        if (spec.secondaryActions.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: spec.secondaryActions.map((action) {
              final accent = action.color ??
                  (isDark ? Colors.white70 : const Color(0xFF334155));
              return OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: accent,
                  side: BorderSide(
                    color: action.color != null
                        ? action.color!.withAlpha(140)
                        : (isDark ? Colors.white24 : const Color(0xFFCBD5E1)),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () => onSendScoringEvent(
                  eventType: action.eventType,
                  eventValue: action.eventValue,
                ),
                child: Text(
                  context.tr(action.label),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              );
            }).toList(),
          ),
        ],

        // 6. Key Actions Row (-1 / UNDO)
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFDC2626),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () =>
                    onSendScoringEvent(eventType: 'DEDUCT', eventValue: 1),
                icon: const Icon(Icons.remove_circle_outline_rounded, size: 17),
                label: Text(
                  context.tr(spec.deductLabel),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF59E0B),
                  foregroundColor: const Color(0xFF0F172A),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: onUndoLastEvent,
                icon: const Icon(Icons.undo_rounded, size: 17),
                label: Text(
                  context.tr('UNDO'),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
