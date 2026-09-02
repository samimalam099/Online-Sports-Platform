class AiModel {
  final String id;
  final String name;
  final String version;
  final String sport;
  final String task; // e.g. 'pose_detection', 'swing_analysis'
  final String status; // 'active', 'deprecated', 'experimental'

  const AiModel({
    required this.id,
    required this.name,
    required this.version,
    required this.sport,
    required this.task,
    required this.status,
  });

  String get fullModelIdentifier => '$sport-$task-$version';
}
