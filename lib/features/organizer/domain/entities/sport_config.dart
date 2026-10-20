import 'package:flutter/material.dart';

class SportFormatConfig {
  final String id;
  final String name;
  final String description;
  final int defaultPlayersPerTeam;
  final int? defaultOvers;

  const SportFormatConfig({
    required this.id,
    required this.name,
    required this.description,
    this.defaultPlayersPerTeam = 11,
    this.defaultOvers,
  });
}

class CustomGameConfig {
  final String gameName;
  final String gameDescription;
  final int numberOfPlayers;
  final bool isTeamBased;
  final String matchDuration;
  final String scoringSystem;
  final String matchFormat;
  final String substitutionRules;
  final String customRules;

  const CustomGameConfig({
    this.gameName = '',
    this.gameDescription = '',
    this.numberOfPlayers = 1,
    this.isTeamBased = true,
    this.matchDuration = '',
    this.scoringSystem = '',
    this.matchFormat = '',
    this.substitutionRules = '',
    this.customRules = '',
  });

  Map<String, dynamic> toJson() => {
        'gameName': gameName,
        'gameDescription': gameDescription,
        'numberOfPlayers': numberOfPlayers,
        'isTeamBased': isTeamBased,
        'matchDuration': matchDuration,
        'scoringSystem': scoringSystem,
        'matchFormat': matchFormat,
        'substitutionRules': substitutionRules,
        'customRules': customRules,
      };

  factory CustomGameConfig.fromJson(Map<String, dynamic> json) =>
      CustomGameConfig(
        gameName: json['gameName'] as String? ?? '',
        gameDescription: json['gameDescription'] as String? ?? '',
        numberOfPlayers: json['numberOfPlayers'] as int? ?? 1,
        isTeamBased: json['isTeamBased'] as bool? ?? true,
        matchDuration: json['matchDuration'] as String? ?? '',
        scoringSystem: json['scoringSystem'] as String? ?? '',
        matchFormat: json['matchFormat'] as String? ?? '',
        substitutionRules: json['substitutionRules'] as String? ?? '',
        customRules: json['customRules'] as String? ?? '',
      );
}

class SportConfig {
  final String id;
  final String name;
  final IconData icon;
  final String description;
  final bool isTeamSport;
  final List<SportFormatConfig> formats;
  final List<String> defaultRules;

  const SportConfig({
    required this.id,
    required this.name,
    required this.icon,
    required this.description,
    required this.isTeamSport,
    required this.formats,
    required this.defaultRules,
  });
}

class SportConfigRegistry {
  static final List<SportConfig> allSports = [
    const SportConfig(
      id: 'cricket',
      name: 'Cricket',
      icon: Icons.sports_cricket_rounded,
      description: 'Bat & ball team sport (T20, ODI, Test, Limited Overs)',
      isTeamSport: true,
      formats: [
        SportFormatConfig(id: 'cricket_tennis_ball', name: 'Tennis Ball Cricket', description: 'Tennis ball matches (Hard/Soft tennis ball)', defaultPlayersPerTeam: 11, defaultOvers: 10),
        SportFormatConfig(id: 'cricket_leather_ball', name: 'Leather Ball Cricket', description: 'Official leather ball matches (Red/White leather ball)', defaultPlayersPerTeam: 11, defaultOvers: 20),
        SportFormatConfig(id: 'cricket_t20', name: 'T20', description: '20 overs per side', defaultPlayersPerTeam: 11, defaultOvers: 20),
        SportFormatConfig(id: 'cricket_odi', name: 'ODI', description: '50 overs per side', defaultPlayersPerTeam: 11, defaultOvers: 50),
        SportFormatConfig(id: 'cricket_test', name: 'Test', description: 'Multi-day match', defaultPlayersPerTeam: 11),
        SportFormatConfig(id: 'cricket_5overs', name: '5 Overs', description: '5 overs quick match', defaultPlayersPerTeam: 8, defaultOvers: 5),
        SportFormatConfig(id: 'cricket_10overs', name: '10 Overs (T10)', description: '10 overs per side', defaultPlayersPerTeam: 10, defaultOvers: 10),
        SportFormatConfig(id: 'cricket_15overs', name: '15 Overs', description: '15 overs per side', defaultPlayersPerTeam: 11, defaultOvers: 15),
        SportFormatConfig(id: 'cricket_20overs', name: '20 Overs', description: 'Standard 20 overs', defaultPlayersPerTeam: 11, defaultOvers: 20),
        SportFormatConfig(id: 'cricket_custom', name: 'Custom Overs', description: 'Configurable overs', defaultPlayersPerTeam: 11),
      ],
      defaultRules: [
        'Each team must have 11 players registered in the playing XI.',
        'Standard ICC / MCC Cricket playing conditions apply.',
        'No-balls will result in a Free Hit in T20 & T10 matches.',
        'Maximum overs per bowler is 20% of total innings overs.',
        'DRS & Umpire Decision Review System applicable where camera feeds are active.',
      ],
    ),
    const SportConfig(
      id: 'tennis_cricket',
      name: 'Tennis Ball Cricket',
      icon: Icons.sports_cricket_rounded,
      description: 'Hard & soft tennis ball cricket tournaments',
      isTeamSport: true,
      formats: [
        SportFormatConfig(id: 'tc_8overs', name: '8 Overs', description: '8 overs per side', defaultPlayersPerTeam: 8, defaultOvers: 8),
        SportFormatConfig(id: 'tc_10overs', name: '10 Overs (T10)', description: '10 overs per side', defaultPlayersPerTeam: 10, defaultOvers: 10),
        SportFormatConfig(id: 'tc_12overs', name: '12 Overs', description: '12 overs per side', defaultPlayersPerTeam: 11, defaultOvers: 12),
        SportFormatConfig(id: 'tc_15overs', name: '15 Overs', description: '15 overs per side', defaultPlayersPerTeam: 11, defaultOvers: 15),
        SportFormatConfig(id: 'tc_custom', name: 'Custom Overs', description: 'Configurable overs', defaultPlayersPerTeam: 11),
      ],
      defaultRules: [
        'Hard or Soft Tennis Ball matches.',
        'Maximum 2 or 3 overs per bowler.',
        'Underarm or Overarm bowling according to tournament rules.',
      ],
    ),
    const SportConfig(
      id: 'box_cricket',
      name: 'Box Cricket',
      icon: Icons.sports_cricket_outlined,
      description: 'Enclosed turf & net box cricket tournaments',
      isTeamSport: true,
      formats: [
        SportFormatConfig(id: 'bc_6overs', name: '6 Overs Box', description: '6 overs per side enclosed turf', defaultPlayersPerTeam: 6, defaultOvers: 6),
        SportFormatConfig(id: 'bc_8overs', name: '8 Overs Box', description: '8 overs per side', defaultPlayersPerTeam: 8, defaultOvers: 8),
        SportFormatConfig(id: 'bc_10overs', name: '10 Overs Box', description: '10 overs per side', defaultPlayersPerTeam: 8, defaultOvers: 10),
        SportFormatConfig(id: 'bc_custom', name: 'Custom Box Cricket', description: 'Configurable turf overs & rules', defaultPlayersPerTeam: 7),
      ],
      defaultRules: [
        'Matches played inside enclosed turf / box nets.',
        'Underarm or overarm bowling according to tournament rules.',
        'Hitting directly out of the box/net without bounce is OUT.',
        'Wall touches and net deflections score runs as per turf markings.',
        'Maximum 2 overs per bowler.',
      ],
    ),
    const SportConfig(
      id: 'football',
      name: 'Football',
      icon: Icons.sports_soccer_rounded,
      description: 'Association football (5v5, 7v7, 11v11)',
      isTeamSport: true,
      formats: [
        SportFormatConfig(id: 'football_5v5', name: '5v5 Futsal', description: '5 players per side indoor/turf', defaultPlayersPerTeam: 5),
        SportFormatConfig(id: 'football_7v7', name: '7v7 Mini Soccer', description: '7 players per side medium field', defaultPlayersPerTeam: 7),
        SportFormatConfig(id: 'football_11v11', name: '11v11 Standard', description: 'Standard FIFA regulation field', defaultPlayersPerTeam: 11),
        SportFormatConfig(id: 'football_custom', name: 'Custom Format', description: 'Custom team size & rules', defaultPlayersPerTeam: 7),
      ],
      defaultRules: [
        'FIFA Laws of the Game apply.',
        'Match duration: Two halves of 45 mins for 11v11 (20 mins for 5v5).',
        'Rolling substitutions allowed for 5v5 and 7v7 formats.',
        'Yellow card results in 2-minute sin bin in 5v5 matches.',
        'Penalty shootout (5 kicks) in case of knockout ties.',
      ],
    ),
    const SportConfig(
      id: 'basketball',
      name: 'Basketball',
      icon: Icons.sports_basketball_rounded,
      description: '3v3 Half court or 5v5 Full court basketball',
      isTeamSport: true,
      formats: [
        SportFormatConfig(id: 'basketball_3v3', name: '3v3 Half Court', description: 'FIBA 3x3 half-court format', defaultPlayersPerTeam: 3),
        SportFormatConfig(id: 'basketball_5v5', name: '5v5 Full Court', description: 'Standard FIBA full court format', defaultPlayersPerTeam: 5),
        SportFormatConfig(id: 'basketball_custom', name: 'Custom Format', description: 'Custom rules & time limits', defaultPlayersPerTeam: 5),
      ],
      defaultRules: [
        'FIBA official rules apply.',
        'Shot clock: 24 seconds for 5v5, 12 seconds for 3x3.',
        'Personal fouls limit: 5 fouls for 5v5 (6 in NBA).',
        'Overtime: 5 minutes period in case of a tie.',
      ],
    ),
    const SportConfig(
      id: 'volleyball',
      name: 'Volleyball',
      icon: Icons.sports_volleyball_rounded,
      description: 'Indoor 6v6 or Beach 2v2 volleyball',
      isTeamSport: true,
      formats: [
        SportFormatConfig(id: 'volleyball_indoor', name: 'Indoor 6v6', description: 'Standard 6 players indoor court', defaultPlayersPerTeam: 6),
        SportFormatConfig(id: 'volleyball_beach', name: 'Beach 2v2', description: '2 players outdoor sand court', defaultPlayersPerTeam: 2),
        SportFormatConfig(id: 'volleyball_custom', name: 'Custom Format', description: 'Custom set scoring & team size', defaultPlayersPerTeam: 6),
      ],
      defaultRules: [
        'FIVB official rules apply.',
        'Best of 3 or 5 sets (Rally scoring up to 25 points).',
        'Deciding set played to 15 points with a 2-point lead.',
        'Maximum 3 touches per side before returning over net.',
      ],
    ),
    const SportConfig(
      id: 'kabaddi',
      name: 'Kabaddi',
      icon: Icons.sports_kabaddi_rounded,
      description: 'Standard Mat 7v7 or Circle Kabaddi',
      isTeamSport: true,
      formats: [
        SportFormatConfig(id: 'kabaddi_standard', name: 'Standard 7v7', description: 'Pro Kabaddi mat format', defaultPlayersPerTeam: 7),
        SportFormatConfig(id: 'kabaddi_circle', name: 'Circle Kabaddi', description: 'Outdoor circular boundary style', defaultPlayersPerTeam: 8),
        SportFormatConfig(id: 'kabaddi_custom', name: 'Custom Kabaddi', description: 'Custom duration & points', defaultPlayersPerTeam: 7),
      ],
      defaultRules: [
        'AKFI / Pro Kabaddi League rules apply.',
        'Raid duration: Maximum 30 seconds per raid.',
        'Do-or-Die raid active on 3rd empty raid.',
        'Super Tackle awards 2 points when 3 or fewer defenders are on mat.',
      ],
    ),
    const SportConfig(
      id: 'kho_kho',
      name: 'Kho-Kho',
      icon: Icons.directions_run_rounded,
      description: 'Traditional 9v9 or Ultimate Kho-Kho (Wazir format)',
      isTeamSport: true,
      formats: [
        SportFormatConfig(id: 'kho_traditional', name: 'Traditional 9v9', description: 'Standard KKFI 9 chasers & 3 runners format', defaultPlayersPerTeam: 9),
        SportFormatConfig(id: 'kho_ultimate', name: 'Ultimate Kho-Kho (UKK)', description: 'Fast mat format with Wazir & Powerplay rules', defaultPlayersPerTeam: 9),
        SportFormatConfig(id: 'kho_custom', name: 'Custom Kho-Kho', description: 'Custom turn duration & squad size', defaultPlayersPerTeam: 9),
      ],
      defaultRules: [
        'KKFI / Ultimate Kho Kho rules apply.',
        'Match duration: 2 innings with 2 turns of 9 minutes (or 7 mins in UKK).',
        'Chasers sit in opposite directions along the central lane.',
        'Active chaser gives "KHO" by touching back of sitting teammate.',
        'Wazir can run in both directions (Ultimate Kho-Kho format).',
      ],
    ),
    const SportConfig(
      id: 'hockey',
      name: 'Field Hockey',
      icon: Icons.sports_hockey_rounded,
      description: 'Outdoor 11v11 or Indoor 5s Hockey',
      isTeamSport: true,
      formats: [
        SportFormatConfig(id: 'hockey_11v11', name: '11v11 Standard', description: 'Standard FIH outdoor field hockey', defaultPlayersPerTeam: 11),
        SportFormatConfig(id: 'hockey_5s', name: 'Hockey 5s', description: 'Fast-paced 5 players per side', defaultPlayersPerTeam: 5),
        SportFormatConfig(id: 'hockey_custom', name: 'Custom Format', description: 'Custom rules & match length', defaultPlayersPerTeam: 11),
      ],
      defaultRules: [
        'FIH official rules apply.',
        'Match duration: Four 15-minute quarters.',
        'Self-pass allowed on free hits.',
        'Shootout competition in case of knockout tie.',
      ],
    ),
    const SportConfig(
      id: 'tennis',
      name: 'Tennis',
      icon: Icons.sports_tennis_rounded,
      description: 'Racket sport played individually or in pairs',
      isTeamSport: false,
      formats: [
        SportFormatConfig(id: 'tennis_singles', name: 'Singles', description: '1v1 Individual match', defaultPlayersPerTeam: 1),
        SportFormatConfig(id: 'tennis_doubles', name: 'Doubles', description: '2v2 Pairs match', defaultPlayersPerTeam: 2),
        SportFormatConfig(id: 'tennis_mixed', name: 'Mixed Doubles', description: 'Male & Female pair match', defaultPlayersPerTeam: 2),
      ],
      defaultRules: [
        'ITF official playing rules apply.',
        'Best of 3 sets with tie-break at 6-6 in all sets.',
        'Deuce rule applies (Advantage scoring).',
        'Foot fault and service let rules enforced.',
      ],
    ),
    const SportConfig(
      id: 'badminton',
      name: 'Badminton',
      icon: Icons.sports_tennis_outlined,
      description: 'Shuttlecock racket game in singles or doubles',
      isTeamSport: false,
      formats: [
        SportFormatConfig(id: 'badminton_singles', name: 'Singles', description: '1v1 Individual match', defaultPlayersPerTeam: 1),
        SportFormatConfig(id: 'badminton_doubles', name: 'Doubles', description: '2v2 Pairs match', defaultPlayersPerTeam: 2),
        SportFormatConfig(id: 'badminton_mixed', name: 'Mixed Doubles', description: 'Mixed pairs match', defaultPlayersPerTeam: 2),
      ],
      defaultRules: [
        'BWF official rules apply.',
        'Best of 3 games of 21 points each.',
        'At 20-all, the side which gains a 2 point lead first wins.',
        'Service height rule (1.15m) enforced.',
      ],
    ),
    const SportConfig(
      id: 'table_tennis',
      name: 'Table Tennis',
      icon: Icons.sports_handball_rounded,
      description: 'Ping-pong singles and doubles competition',
      isTeamSport: false,
      formats: [
        SportFormatConfig(id: 'tt_singles', name: 'Singles', description: '1v1 Individual match', defaultPlayersPerTeam: 1),
        SportFormatConfig(id: 'tt_doubles', name: 'Doubles', description: '2v2 Pairs match', defaultPlayersPerTeam: 2),
        SportFormatConfig(id: 'tt_mixed', name: 'Mixed Doubles', description: 'Mixed pairs match', defaultPlayersPerTeam: 2),
      ],
      defaultRules: [
        'ITTF official rules apply.',
        'Best of 5 or 7 games of 11 points each.',
        'Service alternates every 2 points.',
      ],
    ),
    const SportConfig(
      id: 'pickleball',
      name: 'Pickleball',
      icon: Icons.sports_tennis_rounded,
      description: 'Paddle sport combining tennis, badminton & ping-pong',
      isTeamSport: false,
      formats: [
        SportFormatConfig(id: 'pb_singles', name: 'Singles', description: '1v1 Individual match', defaultPlayersPerTeam: 1),
        SportFormatConfig(id: 'pb_doubles', name: 'Doubles', description: '2v2 Pairs match', defaultPlayersPerTeam: 2),
        SportFormatConfig(id: 'pb_mixed', name: 'Mixed Doubles', description: 'Mixed doubles pair match', defaultPlayersPerTeam: 2),
      ],
      defaultRules: [
        'USA Pickleball / IFP official rules apply.',
        'Points scored only on serve up to 11 or 15 points.',
        'Non-Volley Zone (The Kitchen) rule strictly enforced.',
        'Two-bounce rule applies on serve and return.',
      ],
    ),
    const SportConfig(
      id: 'squash',
      name: 'Squash',
      icon: Icons.sports_tennis_outlined,
      description: 'Racket sport played in enclosed 4-walled court',
      isTeamSport: false,
      formats: [
        SportFormatConfig(id: 'squash_singles', name: 'Singles 1v1', description: 'Standard 1v1 match', defaultPlayersPerTeam: 1),
        SportFormatConfig(id: 'squash_doubles', name: 'Doubles 2v2', description: '2v2 court match', defaultPlayersPerTeam: 2),
      ],
      defaultRules: [
        'World Squash Federation (WSF) rules apply.',
        'PAR (Point-A-Rally) scoring to 11 points, best of 5 games.',
        'Let and Stroke decisions given by referee.',
      ],
    ),
    const SportConfig(
      id: 'swimming',
      name: 'Swimming',
      icon: Icons.pool_rounded,
      description: 'Aquatic races across strokes (Freestyle, Butterfly, Relay)',
      isTeamSport: false,
      formats: [
        SportFormatConfig(id: 'swim_freestyle', name: 'Freestyle (50m/100m/200m)', description: 'Individual sprint/distance', defaultPlayersPerTeam: 1),
        SportFormatConfig(id: 'swim_butterfly', name: 'Butterfly / Breaststroke', description: 'Stroke specific races', defaultPlayersPerTeam: 1),
        SportFormatConfig(id: 'swim_relay', name: 'Medley / Freestyle Relay', description: '4x50m or 4x100m team relay', defaultPlayersPerTeam: 4),
      ],
      defaultRules: [
        'World Aquatics (FINA) rules apply.',
        'False start rule: Automatic disqualification on false start.',
        'Touch pad timing used for official records.',
      ],
    ),
    const SportConfig(
      id: 'golf',
      name: 'Golf',
      icon: Icons.golf_course_rounded,
      description: '18-hole precision sport (Stroke play, Match play)',
      isTeamSport: false,
      formats: [
        SportFormatConfig(id: 'golf_stroke', name: 'Stroke Play', description: 'Total strokes over 18 holes', defaultPlayersPerTeam: 1),
        SportFormatConfig(id: 'golf_match', name: 'Match Play', description: 'Hole by hole competition', defaultPlayersPerTeam: 1),
        SportFormatConfig(id: 'golf_scramble', name: 'Team Scramble', description: 'Best ball team format', defaultPlayersPerTeam: 4),
      ],
      defaultRules: [
        'R&A / USGA official rules of golf apply.',
        'Maximum 14 clubs allowed in player bag.',
        'Out of bounds & water hazard penalty strokes apply.',
      ],
    ),
    const SportConfig(
      id: 'athletics',
      name: 'Athletics & Track',
      icon: Icons.directions_run_rounded,
      description: 'Track sprints, middle distance, relays & field events',
      isTeamSport: false,
      formats: [
        SportFormatConfig(id: 'ath_sprints', name: 'Track Sprints (100m/200m/400m)', description: 'Sprint races', defaultPlayersPerTeam: 1),
        SportFormatConfig(id: 'ath_distance', name: 'Middle & Long Distance', description: '800m, 1500m, 5000m', defaultPlayersPerTeam: 1),
        SportFormatConfig(id: 'ath_relay', name: 'Relay (4x100m / 4x400m)', description: 'Baton transfer relay team', defaultPlayersPerTeam: 4),
      ],
      defaultRules: [
        'World Athletics rules apply.',
        'Lanes must be maintained during sprint events.',
        'Relay baton exchange zone rules apply.',
      ],
    ),
    const SportConfig(
      id: 'boxing',
      name: 'Boxing',
      icon: Icons.sports_mma_rounded,
      description: 'Combat sport across weight divisions',
      isTeamSport: false,
      formats: [
        SportFormatConfig(id: 'box_amateur', name: 'Amateur (3 Rounds x 3 Mins)', description: 'Headgear & 10-point must system', defaultPlayersPerTeam: 1),
        SportFormatConfig(id: 'box_pro', name: 'Professional (6/8/10 Rounds)', description: 'Pro bout format', defaultPlayersPerTeam: 1),
      ],
      defaultRules: [
        'IBA / WBO boxing regulations apply.',
        'Weighted division weigh-ins required 24 hours prior.',
        '3-Knockdown rule and standing 8-count in effect.',
      ],
    ),
    const SportConfig(
      id: 'mma',
      name: 'Martial Arts / MMA',
      icon: Icons.sports_kabaddi_outlined,
      description: 'Mixed Martial Arts, Karate, Taekwondo & Judo',
      isTeamSport: false,
      formats: [
        SportFormatConfig(id: 'mma_standard', name: 'MMA Octagon (3x5 Mins)', description: 'Striking & grappling mixed bout', defaultPlayersPerTeam: 1),
        SportFormatConfig(id: 'mma_karate', name: 'Karate / Taekwondo Kumite', description: 'Point scoring combat match', defaultPlayersPerTeam: 1),
      ],
      defaultRules: [
        'Unified Rules of Mixed Martial Arts apply.',
        'No strikes to back of head or groin area.',
        'Tapout, submission, KO, TKO, or judge decision endings.',
      ],
    ),
    const SportConfig(
      id: 'wrestling',
      name: 'Wrestling',
      icon: Icons.sports_kabaddi_rounded,
      description: 'Freestyle and Greco-Roman wrestling bouts',
      isTeamSport: false,
      formats: [
        SportFormatConfig(id: 'wrestle_freestyle', name: 'Freestyle Wrestling', description: 'Upper & lower body holds allowed', defaultPlayersPerTeam: 1),
        SportFormatConfig(id: 'wrestle_greco', name: 'Greco-Roman Wrestling', description: 'Upper body holds only', defaultPlayersPerTeam: 1),
      ],
      defaultRules: [
        'United World Wrestling (UWW) rules apply.',
        'Bout length: Two periods of 3 minutes.',
        'Victory by Fall (Pin) ends bout instantly.',
      ],
    ),
    const SportConfig(
      id: 'archery',
      name: 'Archery',
      icon: Icons.ads_click_rounded,
      description: 'Target archery with recurve or compound bows',
      isTeamSport: false,
      formats: [
        SportFormatConfig(id: 'archery_recurve', name: 'Recurve 70m', description: 'Olympic recurve target distance', defaultPlayersPerTeam: 1),
        SportFormatConfig(id: 'archery_compound', name: 'Compound 50m', description: 'Compound bow target distance', defaultPlayersPerTeam: 1),
      ],
      defaultRules: [
        'World Archery official rules apply.',
        'Set system for recurve matches (6 points to win).',
        'Cumulative score for compound matches (15 arrows).',
      ],
    ),
    const SportConfig(
      id: 'shooting',
      name: 'Shooting Sports',
      icon: Icons.center_focus_strong_rounded,
      description: 'Air rifle, air pistol 10m & trap shooting',
      isTeamSport: false,
      formats: [
        SportFormatConfig(id: 'shoot_rifle10m', name: '10m Air Rifle', description: '60 shots standing qualification', defaultPlayersPerTeam: 1),
        SportFormatConfig(id: 'shoot_pistol10m', name: '10m Air Pistol', description: '60 shots standing qualification', defaultPlayersPerTeam: 1),
      ],
      defaultRules: [
        'ISSF official rules apply.',
        'Electronic target scoring in decimal values.',
        'Safety flag must be inserted in barrel when not firing.',
      ],
    ),
    const SportConfig(
      id: 'billiard',
      name: 'Billiard & Snooker',
      icon: Icons.sports_handball_outlined,
      description: 'Cue sports: 8-Ball Pool, 9-Ball, 15 Reds Snooker',
      isTeamSport: false,
      formats: [
        SportFormatConfig(id: 'cue_8ball', name: '8-Ball Pool', description: 'Solids & stripes pool format', defaultPlayersPerTeam: 1),
        SportFormatConfig(id: 'cue_9ball', name: '9-Ball Pool', description: 'Sequential ball potting format', defaultPlayersPerTeam: 1),
        SportFormatConfig(id: 'cue_snooker', name: 'Snooker Frames', description: '15 red balls + 6 colors', defaultPlayersPerTeam: 1),
      ],
      defaultRules: [
        'WPA / WPBSA official pool & snooker regulations apply.',
        'Foul on scratch or object ball off table.',
      ],
    ),
    const SportConfig(
      id: 'motor_sport',
      name: 'Motor Sport / Go-Kart',
      icon: Icons.sports_motorsports_rounded,
      description: 'Go-karting, circuit racing, and time-attack sprints',
      isTeamSport: false,
      formats: [
        SportFormatConfig(id: 'kart_sprint', name: 'Sprint Race (15 Laps)', description: 'Fast individual sprint laps', defaultPlayersPerTeam: 1),
        SportFormatConfig(id: 'kart_endurance', name: 'Team Endurance (1 Hour)', description: 'Relay driver changes', defaultPlayersPerTeam: 3),
        SportFormatConfig(id: 'kart_time_attack', name: 'Time Attack (Best Lap)', description: 'Fastest single lap qualifying', defaultPlayersPerTeam: 1),
      ],
      defaultRules: [
        'Helmets and safety gear mandatory at all times on track.',
        'No deliberate bumping or aggressive track blocking.',
        'Yellow flag indicates slow down; red flag indicates race stop.',
      ],
    ),
    const SportConfig(
      id: 'snooker',
      name: 'Snooker',
      icon: Icons.sports_handball_outlined,
      description: 'Cue sports: 15 Reds Snooker, 8-Ball, 9-Ball Pool',
      isTeamSport: false,
      formats: [
        SportFormatConfig(id: 'cue_snooker', name: 'Snooker (Best of 5/7 Frames)', description: '15 red balls + 6 colors', defaultPlayersPerTeam: 1),
        SportFormatConfig(id: 'cue_8ball', name: '8-Ball Pool', description: 'Solids & stripes pool format', defaultPlayersPerTeam: 1),
        SportFormatConfig(id: 'cue_9ball', name: '9-Ball Pool', description: 'Sequential ball potting format', defaultPlayersPerTeam: 1),
      ],
      defaultRules: [
        'WPBSA / WPA official rules apply.',
        'Miss rule in snooker enforced at referee discretion.',
        'Foul on break or cue ball in hand rules apply.',
      ],
    ),
    const SportConfig(
      id: 'handball',
      name: 'Handball',
      icon: Icons.sports_handball_rounded,
      description: 'Fast-paced 7v7 team handball',
      isTeamSport: true,
      formats: [
        SportFormatConfig(id: 'hb_indoor7v7', name: '7v7 Indoor Handball', description: 'Standard 7 players court handball', defaultPlayersPerTeam: 7),
        SportFormatConfig(id: 'hb_beach', name: 'Beach Handball 4v4', description: '4 players sand court handball', defaultPlayersPerTeam: 4),
      ],
      defaultRules: [
        'IHF official rules apply.',
        'Match duration: Two 30-minute halves.',
        '3-step rule and 3-second ball possession rule.',
      ],
    ),
    const SportConfig(
      id: 'rugby',
      name: 'Rugby',
      icon: Icons.sports_rugby_rounded,
      description: 'Rugby Sevens (7v7) or Rugby Union (15v15)',
      isTeamSport: true,
      formats: [
        SportFormatConfig(id: 'rugby_7s', name: 'Rugby Sevens 7v7', description: 'Fast 7 mins per half format', defaultPlayersPerTeam: 7),
        SportFormatConfig(id: 'rugby_15s', name: 'Rugby Union 15v15', description: 'Full 80-minute match', defaultPlayersPerTeam: 15),
      ],
      defaultRules: [
        'World Rugby official laws apply.',
        'Backward passing only.',
        'Tries award 5 points, conversions award 2 points.',
      ],
    ),
    const SportConfig(
      id: 'padel',
      name: 'Padel',
      icon: Icons.sports_tennis_rounded,
      description: 'Enclosed glass-walled doubles racket sport',
      isTeamSport: false,
      formats: [
        SportFormatConfig(id: 'padel_doubles', name: 'Doubles 2v2', description: 'Standard 2v2 padel court match', defaultPlayersPerTeam: 2),
        SportFormatConfig(id: 'padel_singles', name: 'Singles 1v1', description: 'Narrow court 1v1 match', defaultPlayersPerTeam: 1),
      ],
      defaultRules: [
        'International Padel Federation (FIP) rules apply.',
        'Underhand serve required into diagonal service box.',
        'Balls can be played off glass walls after bounce.',
      ],
    ),
    const SportConfig(
      id: 'chess',
      name: 'Chess',
      icon: Icons.psychology_rounded,
      description: 'Strategic board game (Classical, Rapid, Blitz)',
      isTeamSport: false,
      formats: [
        SportFormatConfig(id: 'chess_classical', name: 'Classical', description: '90 mins + 30 sec increment', defaultPlayersPerTeam: 1),
        SportFormatConfig(id: 'chess_rapid', name: 'Rapid', description: '15 mins + 10 sec increment', defaultPlayersPerTeam: 1),
        SportFormatConfig(id: 'chess_blitz', name: 'Blitz', description: '3 mins + 2 sec increment', defaultPlayersPerTeam: 1),
      ],
      defaultRules: [
        'FIDE official laws of chess apply.',
        'Swiss system or Round Robin pairings.',
        'Touch-move rule enforced.',
      ],
    ),
    const SportConfig(
      id: 'cycling',
      name: 'Cycling',
      icon: Icons.directions_bike_rounded,
      description: 'Road racing, time trials & mountain biking',
      isTeamSport: false,
      formats: [
        SportFormatConfig(id: 'cycle_road', name: 'Road Race (40km/80km)', description: 'Mass start road race', defaultPlayersPerTeam: 1),
        SportFormatConfig(id: 'cycle_tt', name: 'Individual Time Trial', description: 'Solo racing against the clock', defaultPlayersPerTeam: 1),
        SportFormatConfig(id: 'cycle_mtb', name: 'Mountain Bike XC', description: 'Off-road cross-country circuit', defaultPlayersPerTeam: 1),
      ],
      defaultRules: [
        'UCI official regulations apply.',
        'Helmets mandatory at all times.',
        'Drafting allowed in road races, prohibited in time trials.',
      ],
    ),
    const SportConfig(
      id: 'skating',
      name: 'Skating & Rollersports',
      icon: Icons.roller_skating_rounded,
      description: 'Inline speed skating & roller hockey',
      isTeamSport: false,
      formats: [
        SportFormatConfig(id: 'skate_speed', name: 'Inline Speed Skating (500m/1000m)', description: 'Track speed races', defaultPlayersPerTeam: 1),
        SportFormatConfig(id: 'skate_hockey', name: 'Roller Hockey 5v5', description: 'Team roller hockey match', defaultPlayersPerTeam: 5),
      ],
      defaultRules: [
        'World Skate rules apply.',
        'Full protective gear (helmet, knee/elbow pads) compulsory.',
      ],
    ),
    const SportConfig(
      id: 'esports',
      name: 'Esports & Gaming',
      icon: Icons.sports_esports_rounded,
      description: 'Competitive gaming (5v5 MOBA, Battle Royale, FPS)',
      isTeamSport: true,
      formats: [
        SportFormatConfig(id: 'esp_moba', name: '5v5 MOBA / FPS (Valorant, BGMI)', description: '5 players squad match', defaultPlayersPerTeam: 5),
        SportFormatConfig(id: 'esp_br', name: 'Battle Royale Squad', description: '4 players survival squad', defaultPlayersPerTeam: 4),
        SportFormatConfig(id: 'esp_1v1', name: '1v1 Fighting / FIFA', description: 'Individual console duel', defaultPlayersPerTeam: 1),
      ],
      defaultRules: [
        'Official game tournament rules apply.',
        'Fair play & Anti-cheat software enforcement mandatory.',
        'Disconnect & pause rules strictly managed by lobby admin.',
      ],
    ),
    const SportConfig(
      id: 'fitness',
      name: 'Fitness & Crossfit',
      icon: Icons.fitness_center_rounded,
      description: 'Functional fitness challenges & powerlifting',
      isTeamSport: false,
      formats: [
        SportFormatConfig(id: 'fit_workout', name: 'WOD Challenge', description: 'Timed functional fitness workout', defaultPlayersPerTeam: 1),
        SportFormatConfig(id: 'fit_powerlift', name: 'Powerlifting Meet', description: 'Squat, Bench Press, Deadlift totals', defaultPlayersPerTeam: 1),
      ],
      defaultRules: [
        'Standard movement standards and rep criteria enforced by judges.',
        'Weight classes & equipment check prior to competition.',
      ],
    ),
    const SportConfig(
      id: 'yoga',
      name: 'Yoga & Wellness',
      icon: Icons.self_improvement_rounded,
      description: 'Asana championships & wellness competitions',
      isTeamSport: false,
      formats: [
        SportFormatConfig(id: 'yoga_asana', name: 'Asana Championship', description: 'Postural hold & flexibility scoring', defaultPlayersPerTeam: 1),
        SportFormatConfig(id: 'yoga_artistic', name: 'Artistic Pair Yoga', description: 'Synchronized pair flow', defaultPlayersPerTeam: 2),
      ],
      defaultRules: [
        'Official Yogasana Sports Federation rules apply.',
        'Judging based on posture stability, alignment, and hold duration.',
      ],
    ),
    const SportConfig(
      id: 'custom_game',
      name: 'Other / Custom Game',
      icon: Icons.tune_rounded,
      description: 'Configure your own custom game, rules & scoring system',
      isTeamSport: true,
      formats: [
        SportFormatConfig(id: 'custom_format', name: 'Custom Format', description: 'User-defined format & rules', defaultPlayersPerTeam: 1),
      ],
      defaultRules: [
        'Organizer custom rules apply.',
        'Participants must adhere to the configured scoring system and match duration.',
      ],
    ),
  ];

  static SportConfig getById(String id) {
    return allSports.firstWhere(
      (s) => s.id == id,
      orElse: () => allSports.last,
    );
  }
}
