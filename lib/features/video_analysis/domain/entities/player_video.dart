import 'video_analysis_enums.dart';

class PlayerVideo {
  final String id;
  final String ownerId;
  final String sportId;
  final String title;
  final String description;
  final String storageReference;
  final String thumbnailReference;
  final Duration duration;
  final int fileSize;
  final VideoVisibility visibility;
  final PlayerVideoStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  const PlayerVideo({
    required this.id,
    required this.ownerId,
    required this.sportId,
    required this.title,
    required this.description,
    required this.storageReference,
    required this.thumbnailReference,
    required this.duration,
    required this.fileSize,
    this.visibility = VideoVisibility.private,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isPrivate => visibility == VideoVisibility.private;
  bool get isCoachShared => visibility == VideoVisibility.coachShared;
  bool get isDeleted => status == PlayerVideoStatus.deleted;
  bool get isReady => status == PlayerVideoStatus.completed;

  double get fileSizeInMB => fileSize / (1024 * 1024);

  PlayerVideo copyWith({
    String? id,
    String? ownerId,
    String? sportId,
    String? title,
    String? description,
    String? storageReference,
    String? thumbnailReference,
    Duration? duration,
    int? fileSize,
    VideoVisibility? visibility,
    PlayerVideoStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PlayerVideo(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      sportId: sportId ?? this.sportId,
      title: title ?? this.title,
      description: description ?? this.description,
      storageReference: storageReference ?? this.storageReference,
      thumbnailReference: thumbnailReference ?? this.thumbnailReference,
      duration: duration ?? this.duration,
      fileSize: fileSize ?? this.fileSize,
      visibility: visibility ?? this.visibility,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
