import '../../domain/entities/movement_sequence.dart';
import '../../domain/entities/performance_metric.dart';
import '../../domain/entities/performance_score.dart';
import '../../domain/entities/video_analysis_enums.dart';
import '../../domain/entities/video_analysis_report.dart';
import '../../domain/services/video_ai_analysis_service.dart';

class MockVideoAiAnalysisService implements VideoAiAnalysisService {
  @override
  Future<VideoAnalysisReport> analyze({
    required String sessionId,
    required String sportId,
    required String analysisType,
    required List<MovementSequence> movements,
    required List<PerformanceMetric> cvMetrics,
  }) async {
    final now = DateTime.now();
    final sport = sportId.toLowerCase();

    List<String> keyObs;
    List<String> strengths;
    List<String> areas;
    List<String> drills;
    List<PerformanceMetric> metrics;
    PerformanceScore score;

    if (sport == 'tennis') {
      keyObs = [
        'Body alignment remained consistent during the preparation stance.',
        'Contact point occurred slightly behind ideal extension zone in 2 attempts.',
        'Shoulder rotation angle reached 85° at peak trophy phase.',
      ];
      strengths = [
        'Excellent shoulder turn during racquet preparation.',
        'High leg drive power generation.',
      ];
      areas = [
        'Consistency of toss release point.',
        'Arm extension at contact point.',
      ];
      drills = [
        'Controlled Serve Toss Repetitions (3x15 tosses)',
        'Trophy Stance Balance Hold Drill',
        'High Extension Target Contact Practice',
      ];
      metrics = [
        PerformanceMetric(
          id: 'm_1',
          sessionId: sessionId,
          name: 'Contact Point Height',
          value: 2.35,
          unit: 'm',
          category: 'Extension',
          confidence: 0.94,
          confidenceLevel: ConfidenceLevel.high,
          interpretation: 'Optimal vertical reach achieved at racquet impact.',
        ),
        PerformanceMetric(
          id: 'm_2',
          sessionId: sessionId,
          name: 'Shoulder Rotation Angle',
          value: 85.0,
          unit: 'deg',
          category: 'Kinetic Chain',
          confidence: 0.91,
          confidenceLevel: ConfidenceLevel.high,
          interpretation: 'Good chest opening and back shoulder turn.',
        ),
        PerformanceMetric(
          id: 'm_3',
          sessionId: sessionId,
          name: 'Balance Score',
          value: 88.0,
          unit: '%',
          category: 'Balance',
          confidence: 0.89,
          confidenceLevel: ConfidenceLevel.high,
          interpretation: 'Stable center of gravity post-landing.',
        ),
      ];
      score = const PerformanceScore(
        value: 86.0,
        scale: 100.0,
        category: 'Overall Form',
        confidence: 0.91,
        confidenceLevel: ConfidenceLevel.high,
      );
    } else if (sport == 'cricket') {
      keyObs = [
        'Head position stayed over the front knee during forward defense.',
        'Bat path showed straight swing line with high elbow follow-through.',
        'Stride length consistent at 1.1 meters.',
      ];
      strengths = [
        'Solid balance at point of ball impact.',
        'Controlled wrist position on defense.',
      ];
      areas = [
        'Weight transfer timing on backfoot shots.',
        'Initial trigger movement speed.',
      ];
      drills = [
        'Stationary Front Foot Drive Drill (3 sets x 20 reps)',
        'High Elbow Mirror Alignment Exercise',
        'Cone Shadow Batting Drills',
      ];
      metrics = [
        PerformanceMetric(
          id: 'm_1',
          sessionId: sessionId,
          name: 'Head Position Angle',
          value: 4.2,
          unit: 'deg',
          category: 'Balance',
          confidence: 0.95,
          confidenceLevel: ConfidenceLevel.high,
          interpretation: 'Head firmly positioned over front knee.',
        ),
        PerformanceMetric(
          id: 'm_2',
          sessionId: sessionId,
          name: 'Front Foot Stride Length',
          value: 1.1,
          unit: 'm',
          category: 'Footwork',
          confidence: 0.92,
          confidenceLevel: ConfidenceLevel.high,
          interpretation: 'Balanced stride providing stable base.',
        ),
      ];
      score = const PerformanceScore(
        value: 89.0,
        scale: 100.0,
        category: 'Batting Technique',
        confidence: 0.93,
        confidenceLevel: ConfidenceLevel.high,
      );
    } else if (sport == 'football') {
      keyObs = [
        'Plant foot aligned correctly 15cm beside the ball.',
        'Knee remained flexed over the ball at contact point.',
        'Hip rotation velocity reached 340°/s on power strike.',
      ];
      strengths = [
        'Strong plant foot stability.',
        'Controlled follow-through arc.',
      ];
      areas = [
        'Upper body lean adjustment on long range passes.',
      ];
      drills = [
        'Plant Foot Target Placement Drill',
        'Low Center-of-Gravity Wall Passing',
      ];
      metrics = [
        PerformanceMetric(
          id: 'm_1',
          sessionId: sessionId,
          name: 'Plant Foot Distance',
          value: 15.0,
          unit: 'cm',
          category: 'Alignment',
          confidence: 0.90,
          confidenceLevel: ConfidenceLevel.high,
          interpretation: 'Ideal distance for clean power generation.',
        ),
      ];
      score = const PerformanceScore(
        value: 84.0,
        scale: 100.0,
        category: 'Shooting Mechanics',
        confidence: 0.90,
        confidenceLevel: ConfidenceLevel.high,
      );
    } else {
      keyObs = [
        'Player movement sequence captured with high clarity.',
        'Posture transitions showed smooth center-of-mass trajectory.',
      ];
      strengths = ['Good foundational athletic posture.'];
      areas = ['Movement acceleration consistency.'];
      drills = ['Dynamic Movement Ladder Drills'];
      metrics = [
        PerformanceMetric(
          id: 'm_1',
          sessionId: sessionId,
          name: 'Posture Score',
          value: 82.0,
          unit: '%',
          category: 'Posture',
          confidence: 0.88,
          confidenceLevel: ConfidenceLevel.high,
          interpretation: 'Stable movement execution.',
        ),
      ];
      score = const PerformanceScore(
        value: 82.0,
        scale: 100.0,
        category: 'Performance',
        confidence: 0.88,
        confidenceLevel: ConfidenceLevel.high,
      );
    }

    return VideoAnalysisReport(
      id: 'report_${DateTime.now().millisecondsSinceEpoch}',
      sessionId: sessionId,
      sportId: sportId,
      sportName: sportId.toUpperCase(),
      analysisType: analysisType,
      summary:
          'AI Computer Vision analysis completed for $analysisType in ${sportId.toUpperCase()}. Key biomechanical keypoints and technical indicators evaluated.',
      keyObservations: keyObs,
      metrics: cvMetrics.isNotEmpty ? cvMetrics : metrics,
      strengths: strengths,
      areasToImprove: areas,
      recommendedDrills: drills,
      overallScore: score,
      confidenceLevel: ConfidenceLevel.high,
      videoQualityMessage:
          'Good lighting and clear player visibility detected. Video quality is sufficient for high-confidence technical analysis.',
      isReliable: true,
      createdAt: now,
    );
  }

  @override
  List<String> generateInsights({
    required String sportId,
    required String analysisType,
    required List<PerformanceMetric> metrics,
  }) {
    return [
      'Maintain knee flex angle during transition phase.',
      'Focus on smooth follow-through rotation.',
    ];
  }

  @override
  List<String> generateRecommendations({
    required String sportId,
    required String analysisType,
    required List<PerformanceMetric> metrics,
  }) {
    return [
      'Perform 3 sets of 15 balance hold repetitions.',
      'Practice video shadow movement drills in front of mirror.',
    ];
  }
}
