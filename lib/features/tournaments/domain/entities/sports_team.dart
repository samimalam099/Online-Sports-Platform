import 'sports_player_profile.dart';

class SportsTeam {
  final String id;
  final String name;
  final String logo;
  final String sportId;
  final String sportName;
  final String captainId;
  final String captainName;
  final String? managerId;
  final String? managerName;
  final List<SportsPlayerProfile> players;
  final String city;
  final String state;
  final double rating;
  final bool isVerified;

  const SportsTeam({
    required this.id,
    required this.name,
    required this.logo,
    required this.sportId,
    required this.sportName,
    required this.captainId,
    required this.captainName,
    this.managerId,
    this.managerName,
    required this.players,
    required this.city,
    required this.state,
    this.rating = 4.5,
    this.isVerified = true,
  });
}
