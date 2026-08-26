enum ActionConfirmationStatus {
  pending,
  confirmed,
  cancelled,
  expired,
}

class AiActionConfirmation {
  final String id;
  final String action; // e.g. "book_venue", "register_tournament"
  final String referenceId; // venueId or tournamentId
  final String summary; // "Book Sawai Mansingh Stadium tomorrow 6 PM for ₹450?"
  final double amount;
  final DateTime expiresAt;
  final ActionConfirmationStatus status;

  const AiActionConfirmation({
    required this.id,
    required this.action,
    required this.referenceId,
    required this.summary,
    required this.amount,
    required this.expiresAt,
    this.status = ActionConfirmationStatus.pending,
  });

  bool get isPending =>
      status == ActionConfirmationStatus.pending &&
      DateTime.now().isBefore(expiresAt);
}
