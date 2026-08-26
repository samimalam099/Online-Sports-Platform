import 'video_analysis_enums.dart';

class ShareAnalysis {
  final String id;
  final String videoAnalysisId;
  final PrivacyLevel privacyLevel;
  final String shareUrl;
  final DateTime sharedAt;

  const ShareAnalysis({
    required this.id,
    required this.videoAnalysisId,
    required this.privacyLevel,
    required this.shareUrl,
    required this.sharedAt,
  });
}
