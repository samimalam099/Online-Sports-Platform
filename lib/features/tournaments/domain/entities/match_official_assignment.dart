import 'tournament_enums.dart';

class MatchOfficialAssignment {
  final String id;
  final String matchId;
  final String officialId;
  final String officialName;
  final String officialAvatar;
  final OfficialRole role;
  final String certificationNumber;
  final bool isConfirmed;
  final DateTime assignedAt;

  const MatchOfficialAssignment({
    required this.id,
    required this.matchId,
    required this.officialId,
    required this.officialName,
    required this.officialAvatar,
    required this.role,
    required this.certificationNumber,
    this.isConfirmed = true,
    required this.assignedAt,
  });
}
