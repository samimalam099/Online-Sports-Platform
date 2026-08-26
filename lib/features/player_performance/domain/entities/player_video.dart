enum PlayerVideoStatus {
  uploading,
  uploaded,
  processing,
  completed,
  failed,
}

class PlayerVideo {
  final String id;
  final String playerId;
  final String sportId;
  final String title;
  final String description;
  final String fileReference;
  final String thumbnailReference;
  final int durationSeconds;
  final PlayerVideoStatus status;
  final DateTime uploadedAt;
  final String signedUrl;

  const PlayerVideo({
    required this.id,
    required this.playerId,
    required this.sportId,
    required this.title,
    required this.description,
    required this.fileReference,
    required this.thumbnailReference,
    required this.durationSeconds,
    required this.status,
    required this.uploadedAt,
    required this.signedUrl,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'playerId': playerId,
      'sportId': sportId,
      'title': title,
      'description': description,
      'fileReference': fileReference,
      'thumbnailReference': thumbnailReference,
      'durationSeconds': durationSeconds,
      'status': status.name,
      'uploadedAt': uploadedAt.toIso8601String(),
      'signedUrl': signedUrl,
    };
  }

  factory PlayerVideo.fromJson(Map<String, dynamic> json) {
    return PlayerVideo(
      id: json['id'] as String? ?? '',
      playerId: json['playerId'] as String? ?? '',
      sportId: json['sportId'] as String? ?? 'badminton',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      fileReference: json['fileReference'] as String? ?? '',
      thumbnailReference: json['thumbnailReference'] as String? ?? '',
      durationSeconds: json['durationSeconds'] as int? ?? 30,
      status: PlayerVideoStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => PlayerVideoStatus.completed,
      ),
      uploadedAt: json['uploadedAt'] != null
          ? DateTime.parse(json['uploadedAt'] as String)
          : DateTime.now(),
      signedUrl: json['signedUrl'] as String? ?? '',
    );
  }
}
