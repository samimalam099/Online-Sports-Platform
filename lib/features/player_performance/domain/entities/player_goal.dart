enum GoalStatus {
  active,
  completed,
  paused,
  cancelled,
}

class PlayerGoal {
  final String id;
  final String playerId;
  final String sportId;
  final String title;
  final String description;
  final String targetMetric;
  final double targetValue;
  final double currentValue;
  final String unit;
  final DateTime deadline;
  final GoalStatus status;
  final DateTime createdAt;

  const PlayerGoal({
    required this.id,
    required this.playerId,
    required this.sportId,
    required this.title,
    required this.description,
    required this.targetMetric,
    required this.targetValue,
    required this.currentValue,
    required this.unit,
    required this.deadline,
    this.status = GoalStatus.active,
    required this.createdAt,
  });

  double get progressPercentage {
    if (targetValue <= 0) return 0.0;
    final pct = (currentValue / targetValue) * 100;
    return pct.clamp(0.0, 100.0);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'playerId': playerId,
      'sportId': sportId,
      'title': title,
      'description': description,
      'targetMetric': targetMetric,
      'targetValue': targetValue,
      'currentValue': currentValue,
      'unit': unit,
      'deadline': deadline.toIso8601String(),
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory PlayerGoal.fromJson(Map<String, dynamic> json) {
    return PlayerGoal(
      id: json['id'] as String? ?? '',
      playerId: json['playerId'] as String? ?? '',
      sportId: json['sportId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      targetMetric: json['targetMetric'] as String? ?? '',
      targetValue: (json['targetValue'] as num?)?.toDouble() ?? 100.0,
      currentValue: (json['currentValue'] as num?)?.toDouble() ?? 0.0,
      unit: json['unit'] as String? ?? '%',
      deadline: json['deadline'] != null
          ? DateTime.parse(json['deadline'] as String)
          : DateTime.now().add(const Duration(days: 30)),
      status: GoalStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => GoalStatus.active,
      ),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
    );
  }
}
