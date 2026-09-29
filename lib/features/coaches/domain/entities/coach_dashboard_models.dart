class CoachDashboardStats {
  final int totalPlayers;
  final int activePlayers;
  final int todaysSessions;
  final int upcomingSessions;
  final int pendingRequests;
  final double attendanceRate;
  final int monthlyEarningsInPaise;
  final int totalEarningsInPaise;

  const CoachDashboardStats({
    required this.totalPlayers,
    required this.activePlayers,
    required this.todaysSessions,
    required this.upcomingSessions,
    required this.pendingRequests,
    required this.attendanceRate,
    required this.monthlyEarningsInPaise,
    required this.totalEarningsInPaise,
  });

  factory CoachDashboardStats.fromJson(Map<String, dynamic> json) {
    return CoachDashboardStats(
      totalPlayers: (json['totalPlayers'] as num?)?.toInt() ?? 0,
      activePlayers: (json['activePlayers'] as num?)?.toInt() ?? 0,
      todaysSessions: (json['todaysSessions'] as num?)?.toInt() ?? 0,
      upcomingSessions: (json['upcomingSessions'] as num?)?.toInt() ?? 0,
      pendingRequests: (json['pendingRequests'] as num?)?.toInt() ?? 0,
      attendanceRate: (json['attendanceRate'] as num?)?.toDouble() ?? 0.0,
      monthlyEarningsInPaise: (json['monthlyEarningsInPaise'] as num?)?.toInt() ?? 0,
      totalEarningsInPaise: (json['totalEarningsInPaise'] as num?)?.toInt() ?? 0,
    );
  }
}

class CoachPlayerItem {
  final String id;
  final String relationshipId;
  final String playerId;
  final String name;
  final String email;
  final String phone;
  final String profileImage;
  final String sport;
  final String status;
  final DateTime joinedAt;
  final String privateNotes;
  final double attendanceRate;
  final int sessionCount;

  const CoachPlayerItem({
    required this.id,
    required this.relationshipId,
    required this.playerId,
    required this.name,
    required this.email,
    required this.phone,
    required this.profileImage,
    required this.sport,
    required this.status,
    required this.joinedAt,
    required this.privateNotes,
    required this.attendanceRate,
    required this.sessionCount,
  });

  factory CoachPlayerItem.fromJson(Map<String, dynamic> json) {
    final p = json['player'] is Map ? json['player'] as Map : {};
    return CoachPlayerItem(
      id: (json['id'] ?? '').toString(),
      relationshipId: (json['id'] ?? '').toString(),
      playerId: (json['playerId'] ?? p['id'] ?? '').toString(),
      name: (p['name'] ?? json['name'] ?? 'Player').toString(),
      email: (p['email'] ?? '').toString(),
      phone: (p['phone'] ?? '').toString(),
      profileImage: (p['profileImage'] ?? '').toString(),
      sport: (json['sport'] ?? 'General Sports').toString(),
      status: (json['status'] ?? 'ACCEPTED').toString(),
      joinedAt: json['createdAt'] != null ? DateTime.parse(json['createdAt'].toString()) : DateTime.now(),
      privateNotes: (json['notes'] ?? '').toString(),
      attendanceRate: (json['attendanceRate'] as num?)?.toDouble() ?? 100.0,
      sessionCount: (json['sessionCount'] as num?)?.toInt() ?? 0,
    );
  }
}

class CoachRequestItem {
  final String id;
  final String playerId;
  final String playerName;
  final String playerEmail;
  final String playerImage;
  final String sport;
  final String status;
  final String note;
  final DateTime createdAt;

  const CoachRequestItem({
    required this.id,
    required this.playerId,
    required this.playerName,
    required this.playerEmail,
    required this.playerImage,
    required this.sport,
    required this.status,
    required this.note,
    required this.createdAt,
  });

  factory CoachRequestItem.fromJson(Map<String, dynamic> json) {
    final p = json['player'] is Map ? json['player'] as Map : {};
    return CoachRequestItem(
      id: (json['id'] ?? '').toString(),
      playerId: (json['playerId'] ?? p['id'] ?? '').toString(),
      playerName: (p['name'] ?? 'Player').toString(),
      playerEmail: (p['email'] ?? '').toString(),
      playerImage: (p['profileImage'] ?? '').toString(),
      sport: (json['sport'] ?? 'Sports').toString(),
      status: (json['status'] ?? 'PENDING').toString(),
      note: (json['note'] ?? '').toString(),
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt'].toString()) : DateTime.now(),
    );
  }
}

class SessionParticipantItem {
  final String id;
  final String playerId;
  final String name;
  final String profileImage;
  final String status;

  const SessionParticipantItem({
    required this.id,
    required this.playerId,
    required this.name,
    required this.profileImage,
    required this.status,
  });

  factory SessionParticipantItem.fromJson(Map<String, dynamic> json) {
    final p = json['player'] is Map ? json['player'] as Map : {};
    return SessionParticipantItem(
      id: (json['id'] ?? '').toString(),
      playerId: (json['playerId'] ?? p['id'] ?? '').toString(),
      name: (p['name'] ?? 'Player').toString(),
      profileImage: (p['profileImage'] ?? '').toString(),
      status: (json['status'] ?? 'REGISTERED').toString(),
    );
  }
}

class CoachSessionItem {
  final String id;
  final String title;
  final String description;
  final String sportName;
  final String date;
  final String startTime;
  final String endTime;
  final String mode;
  final String location;
  final String meetingLink;
  final int maxParticipants;
  final int feeInPaise;
  final String status;
  final List<SessionParticipantItem> participants;

  const CoachSessionItem({
    required this.id,
    required this.title,
    required this.description,
    required this.sportName,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.mode,
    required this.location,
    required this.meetingLink,
    required this.maxParticipants,
    required this.feeInPaise,
    required this.status,
    required this.participants,
  });

  factory CoachSessionItem.fromJson(Map<String, dynamic> json) {
    final rawParts = json['participants'] is List ? json['participants'] as List : [];
    return CoachSessionItem(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? 'Training Session').toString(),
      description: (json['description'] ?? '').toString(),
      sportName: (json['sportName'] ?? 'General').toString(),
      date: (json['date'] ?? '').toString(),
      startTime: (json['startTime'] ?? '').toString(),
      endTime: (json['endTime'] ?? '').toString(),
      mode: (json['mode'] ?? 'OFFLINE').toString(),
      location: (json['location'] ?? '').toString(),
      meetingLink: (json['meetingLink'] ?? '').toString(),
      maxParticipants: (json['maxParticipants'] as num?)?.toInt() ?? 10,
      feeInPaise: (((json['fee'] as num?)?.toDouble() ?? 0.0) * 100).toInt(),
      status: (json['status'] ?? 'UPCOMING').toString(),
      participants: rawParts.whereType<Map>().map((m) => SessionParticipantItem.fromJson(Map<String, dynamic>.from(m))).toList(),
    );
  }
}

class CoachPlanItem {
  final String id;
  final String title;
  final String description;
  final String type;
  final String sportName;
  final String targetLevel;
  final DateTime createdAt;

  const CoachPlanItem({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.sportName,
    required this.targetLevel,
    required this.createdAt,
  });

  factory CoachPlanItem.fromJson(Map<String, dynamic> json) {
    return CoachPlanItem(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? 'Training Plan').toString(),
      description: (json['description'] ?? '').toString(),
      type: (json['type'] ?? 'WEEKLY').toString(),
      sportName: (json['sportName'] ?? 'General').toString(),
      targetLevel: (json['targetLevel'] ?? 'ALL').toString(),
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt'].toString()) : DateTime.now(),
    );
  }
}

class PerformanceRecordItem {
  final String id;
  final String playerId;
  final DateTime date;
  final double overallRating;
  final double skillRating;
  final double fitnessRating;
  final double tacticalRating;
  final double disciplineRating;
  final String strengths;
  final String improvementAreas;
  final String coachNotes;

  const PerformanceRecordItem({
    required this.id,
    required this.playerId,
    required this.date,
    required this.overallRating,
    required this.skillRating,
    required this.fitnessRating,
    required this.tacticalRating,
    required this.disciplineRating,
    required this.strengths,
    required this.improvementAreas,
    required this.coachNotes,
  });

  factory PerformanceRecordItem.fromJson(Map<String, dynamic> json) {
    return PerformanceRecordItem(
      id: (json['id'] ?? '').toString(),
      playerId: (json['playerId'] ?? '').toString(),
      date: json['createdAt'] != null ? DateTime.parse(json['createdAt'].toString()) : DateTime.now(),
      overallRating: (json['overallRating'] as num?)?.toDouble() ?? 8.0,
      skillRating: (json['skillRating'] as num?)?.toDouble() ?? 8.0,
      fitnessRating: (json['fitnessRating'] as num?)?.toDouble() ?? 8.0,
      tacticalRating: (json['tacticalRating'] as num?)?.toDouble() ?? 8.0,
      disciplineRating: (json['disciplineRating'] as num?)?.toDouble() ?? 8.0,
      strengths: (json['strengths'] ?? '').toString(),
      improvementAreas: (json['improvementAreas'] ?? '').toString(),
      coachNotes: (json['coachNotes'] ?? '').toString(),
    );
  }
}
