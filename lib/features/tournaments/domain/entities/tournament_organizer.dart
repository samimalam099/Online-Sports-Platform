class TournamentOrganizer {
  final String id;
  final String name;
  final String logo;
  final String description;
  final bool isVerified;
  final double rating;
  final int tournamentsOrganized;

  const TournamentOrganizer({
    required this.id,
    required this.name,
    required this.logo,
    required this.description,
    this.isVerified = true,
    this.rating = 4.8,
    this.tournamentsOrganized = 12,
  });
}
