import '../../domain/entities/sport_video_analysis_configuration.dart';
import '../../domain/repositories/sports_analysis_rule_repository.dart';

class SportsAnalysisRuleRepositoryImpl implements SportsAnalysisRuleRepository {
  final List<SportVideoAnalysisConfiguration> _configs = const [
    SportVideoAnalysisConfiguration(
      sportId: 'cricket',
      sportName: 'Cricket',
      analysisTypes: [
        AnalysisTypeInfo(
          id: 'batting_technique',
          name: 'Batting Technique',
          description:
              'Analyze stance, head position, backlift, and footwork during shots.',
          iconName: 'sports_cricket',
        ),
        AnalysisTypeInfo(
          id: 'bowling_action',
          name: 'Bowling Action',
          description:
              'Analyze run-up alignment, arm angle, release point, and follow-through.',
          iconName: 'sports_baseball',
        ),
        AnalysisTypeInfo(
          id: 'fielding_movement',
          name: 'Fielding Movement',
          description:
              'Evaluate reaction time, diving stance, and throw accuracy.',
          iconName: 'directions_run',
        ),
        AnalysisTypeInfo(
          id: 'running_wickets',
          name: 'Running Between Wickets',
          description:
              'Track sprint acceleration, turn agility, and bat sliding technique.',
          iconName: 'speed',
        ),
      ],
      metrics: [
        'Head Position Angle',
        'Front Foot Stride Length',
        'Bat Path Consistency',
        'Balance Score',
        'Release Arm Angle',
      ],
      keypoints: [
        'head',
        'left_shoulder',
        'right_shoulder',
        'left_knee',
        'right_knee',
        'wrist'
      ],
      rules: [
        'Keep head stable over the front knee at impact.',
        'Align high elbow in follow-through for straight drives.',
        'Ensure shoulder points toward target line during bowling delivery.',
      ],
      recommendationCategories: [
        'Stance Alignment',
        'Timing & Footwork',
        'Follow-Through Control'
      ],
    ),
    SportVideoAnalysisConfiguration(
      sportId: 'football',
      sportName: 'Football',
      analysisTypes: [
        AnalysisTypeInfo(
          id: 'shooting_mechanics',
          name: 'Shooting Mechanics',
          description:
              'Analyze plant foot placement, knee bend, and striking follow-through.',
          iconName: 'sports_soccer',
        ),
        AnalysisTypeInfo(
          id: 'passing_accuracy',
          name: 'Passing Motion',
          description:
              'Evaluate body orientation, ankle lock, and pass distribution stance.',
          iconName: 'swap_calls',
        ),
        AnalysisTypeInfo(
          id: 'dribbling_agility',
          name: 'Dribbling Agility',
          description:
              'Track low center of gravity, ball proximity, and change of direction.',
          iconName: 'bolt',
        ),
        AnalysisTypeInfo(
          id: 'defensive_movement',
          name: 'Defensive Stance',
          description:
              'Evaluate jockeying angle, deceleration, and tackle timing.',
          iconName: 'shield',
        ),
      ],
      metrics: [
        'Plant Foot Distance',
        'Hip Rotation Velocity',
        'Knee Extension Angle',
        'Balance Score',
        'Agility Change-of-Direction Time',
      ],
      keypoints: [
        'hip',
        'left_ankle',
        'right_ankle',
        'left_knee',
        'right_knee',
        'torso'
      ],
      rules: [
        'Plant foot should point toward the target.',
        'Lean slightly over the ball to prevent high off-target shots.',
        'Maintain low center of gravity during 1v1 jockeying.',
      ],
      recommendationCategories: [
        'Plant Foot Alignment',
        'Striking Form',
        'Body Orientation'
      ],
    ),
    SportVideoAnalysisConfiguration(
      sportId: 'tennis',
      sportName: 'Tennis',
      analysisTypes: [
        AnalysisTypeInfo(
          id: 'serve',
          name: 'Serve Motion',
          description:
              'Toss height, trophy stance, racket drop, contact point, and leg drive.',
          iconName: 'sports_tennis',
        ),
        AnalysisTypeInfo(
          id: 'forehand',
          name: 'Forehand Stroke',
          description:
              'Unit turn, racket path, hip rotation, and follow-through.',
          iconName: 'sports_handball',
        ),
        AnalysisTypeInfo(
          id: 'backhand',
          name: 'Backhand Stroke',
          description:
              'Preparation stance, shoulder rotation, and contact extension.',
          iconName: 'gesture',
        ),
        AnalysisTypeInfo(
          id: 'footwork',
          name: 'Court Footwork',
          description:
              'Split-step timing, lateral recovery, and crossover steps.',
          iconName: 'directions_walk',
        ),
      ],
      metrics: [
        'Contact Point Height',
        'Racket Head Speed',
        'Shoulder Rotation Angle',
        'Balance Score',
        'Split-Step Reaction Time',
      ],
      keypoints: [
        'head',
        'right_elbow',
        'left_wrist',
        'right_wrist',
        'left_hip',
        'right_hip'
      ],
      rules: [
        'Initiate trophy position early during serve toss.',
        'Drive upward through legs before racket drop phase.',
        'Maintain split-step bounce as opponent initiates strike.',
      ],
      recommendationCategories: [
        'Toss Consistency',
        'Kinetic Chain',
        'Recovery Footwork'
      ],
    ),
    SportVideoAnalysisConfiguration(
      sportId: 'badminton',
      sportName: 'Badminton',
      analysisTypes: [
        AnalysisTypeInfo(
          id: 'smash_technique',
          name: 'Smash Technique',
          description:
              'Jump timing, wrist snap, shoulder extension, and steep angle entry.',
          iconName: 'sports_kabaddi',
        ),
        AnalysisTypeInfo(
          id: 'serve_precision',
          name: 'Serve Precision',
          description:
              'Low serve racquet trajectory and short serve consistency.',
          iconName: 'ads_click',
        ),
        AnalysisTypeInfo(
          id: 'court_footwork',
          name: 'Footwork & Lunge',
          description: 'Lunge recovery, corner footwork, and push-off power.',
          iconName: 'fast_rewind',
        ),
      ],
      metrics: [
        'Wrist Extension Angular Speed',
        'Jump Height & Peak Contact Time',
        'Lunge Angle',
        'Footwork Recovery Rate',
      ],
      keypoints: [
        'right_wrist',
        'right_shoulder',
        'right_knee',
        'right_ankle',
        'hip'
      ],
      rules: [
        'Pronate wrist rapidly at highest reachable contact point.',
        'Ensure front knee does not extend past toe during deep lunges.',
      ],
      recommendationCategories: [
        'Wrist Snap Dynamics',
        'Jump Timing',
        'Lunge Recovery'
      ],
    ),
    SportVideoAnalysisConfiguration(
      sportId: 'basketball',
      sportName: 'Basketball',
      analysisTypes: [
        AnalysisTypeInfo(
          id: 'shooting_form',
          name: 'Jump Shot Form',
          description:
              'Set point, elbow alignment, arc angle, and release follow-through.',
          iconName: 'sports_basketball',
        ),
        AnalysisTypeInfo(
          id: 'dribble_crossover',
          name: 'Dribbling & Crossover',
          description:
              'Low stance, dribble height, and lateral displacement speed.',
          iconName: 'subway',
        ),
      ],
      metrics: [
        'Release Angle',
        'Elbow Tuck Angle',
        'Vertical Jump Height',
        'Follow-Through Hold Duration',
      ],
      keypoints: ['right_elbow', 'right_wrist', 'right_knee', 'head', 'ankle'],
      rules: [
        'Keep shooting elbow tucked underneath the ball.',
        'Hold goose-neck follow-through until ball hits rim.',
      ],
      recommendationCategories: ['Shooting Arc', 'Elbow Alignment', 'Balance'],
    ),
  ];

  @override
  Future<List<SportVideoAnalysisConfiguration>> getAllConfigurations() async {
    return _configs;
  }

  @override
  Future<SportVideoAnalysisConfiguration?> getConfigurationForSport(
      String sportId) async {
    try {
      return _configs.firstWhere((c) => c.sportId == sportId);
    } catch (_) {
      // Default fallback configuration for future/unlisted sports
      return SportVideoAnalysisConfiguration(
        sportId: sportId,
        sportName: sportId.toUpperCase(),
        analysisTypes: const [
          AnalysisTypeInfo(
            id: 'general_movement',
            name: 'General Movement Analysis',
            description:
                'Evaluate body balance, posture, posture transition, and speed.',
            iconName: 'fitness_center',
          ),
        ],
        metrics: const [
          'Balance Score',
          'Movement Speed',
          'Posture Consistency'
        ],
        keypoints: const ['head', 'shoulders', 'hips', 'knees', 'ankles'],
        rules: const ['Maintain stable posture throughout performance.'],
        recommendationCategories: const ['General Balance & Posture'],
      );
    }
  }

  @override
  Future<List<AnalysisTypeInfo>> getAvailableAnalysisTypes(
      String sportId) async {
    final cfg = await getConfigurationForSport(sportId);
    return cfg?.analysisTypes ?? [];
  }

  @override
  Future<List<String>> getRulesForAnalysisType({
    required String sportId,
    required String analysisType,
  }) async {
    final cfg = await getConfigurationForSport(sportId);
    return cfg?.rules ?? [];
  }
}
