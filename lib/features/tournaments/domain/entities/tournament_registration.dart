import 'tournament_enums.dart';

class TournamentRegistration {
  final String id;
  final String tournamentId;
  final String tournamentName;
  final String userId;
  final String? captainUserId;
  final String? teamId;
  final String? teamName;
  final RegistrationType registrationType;
  final RegistrationStatus status;
  final String paymentId;
  final int amountInPaise;
  final int platformFeeInPaise;
  final int taxInPaise;
  final int totalAmountInPaise;
  final DateTime createdAt;

  const TournamentRegistration({
    required this.id,
    required this.tournamentId,
    required this.tournamentName,
    required this.userId,
    this.captainUserId,
    this.teamId,
    this.teamName,
    required this.registrationType,
    required this.status,
    required this.paymentId,
    required this.amountInPaise,
    required this.platformFeeInPaise,
    required this.taxInPaise,
    required this.totalAmountInPaise,
    required this.createdAt,
  });
}
