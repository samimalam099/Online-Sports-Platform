enum InvitationStatus {
  pending,
  accepted,
  rejected,
  expired,
}

class TeamInvitation {
  final String id;
  final String teamId;
  final String teamName;
  final String playerId;
  final String invitedBy;
  final InvitationStatus status;
  final DateTime expiresAt;

  const TeamInvitation({
    required this.id,
    required this.teamId,
    required this.teamName,
    required this.playerId,
    required this.invitedBy,
    this.status = InvitationStatus.pending,
    required this.expiresAt,
  });

  bool get isPending =>
      status == InvitationStatus.pending && DateTime.now().isBefore(expiresAt);
}
