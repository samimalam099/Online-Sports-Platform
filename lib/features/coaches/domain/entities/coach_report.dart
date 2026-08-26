import 'coach_enums.dart';

class CoachReport {
  final String id;
  final String coachId;
  final String userId;
  final ReportCategory category;
  final String description;
  final DateTime createdAt;

  const CoachReport({
    required this.id,
    required this.coachId,
    required this.userId,
    required this.category,
    required this.description,
    required this.createdAt,
  });
}
