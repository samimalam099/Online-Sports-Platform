import 'video_analysis_enums.dart';

class VideoAccess {
  final String id;
  final String videoId;
  final String userId;
  final VideoAccessRole role;
  final DateTime? expiresAt;
  final VideoAccessStatus status;

  const VideoAccess({
    required this.id,
    required this.videoId,
    required this.userId,
    required this.role,
    this.expiresAt,
    this.status = VideoAccessStatus.active,
  });

  bool get isActive {
    if (status != VideoAccessStatus.active) return false;
    if (expiresAt != null && DateTime.now().isAfter(expiresAt!)) return false;
    return true;
  }
}
