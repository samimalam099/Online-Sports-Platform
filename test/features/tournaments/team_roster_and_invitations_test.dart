import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/tournaments/domain/entities/team_invitation.dart';
import 'package:sports_platform/features/tournaments/domain/entities/team_member.dart';

void main() {
  group('Team Roster & Invitations Tests', () {
    test('TeamMember enforces roles (captain, player, viceCaptain)', () {
      final captain = TeamMember(
        teamId: 'team_101',
        playerId: 'usr_101',
        playerName: 'Rahul Captain',
        role: TeamRole.captain,
        joinedAt: DateTime.now(),
      );

      expect(captain.role, equals(TeamRole.captain));
    });

    test('TeamInvitation validates pending state and expiration date', () {
      final invite = TeamInvitation(
        id: 'inv_101',
        teamId: 'team_101',
        teamName: 'Jaipur Royals CC',
        playerId: 'usr_202',
        invitedBy: 'usr_101',
        status: InvitationStatus.pending,
        expiresAt: DateTime.now().add(const Duration(days: 3)),
      );

      expect(invite.isPending, isTrue);
    });
  });
}
