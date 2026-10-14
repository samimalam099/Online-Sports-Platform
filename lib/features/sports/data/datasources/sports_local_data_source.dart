import '../models/sport_model.dart';

abstract class SportsLocalDataSource {
  Future<List<SportModel>> getAllSports();
  Future<List<SportModel>> getPopularSports();
  Future<List<SportModel>> searchSports(String query);
  Future<List<SportModel>> filterSports(String category);
  Future<SportModel?> getSportById(String id);
}

class SportsLocalDataSourceImpl implements SportsLocalDataSource {
  static const List<SportModel> _sportsList = [
    SportModel(
      id: 'cricket',
      name: 'Cricket',
      slug: 'cricket',
      iconName: 'sports_cricket_rounded',
      description:
          'Discover cricket academies, nets, turf grounds, coaches, matches and local tournaments near you.',
      categories: ['OUTDOOR', 'TEAM', 'RACKET'],
      isPopular: true,
      popularityScore: 9.9,
    ),
    SportModel(
      id: 'football',
      name: 'Football',
      slug: 'football',
      iconName: 'sports_soccer_rounded',
      description:
          'Book 5-a-side turfs, 11-a-side grounds, join coaching academies and local football leagues.',
      categories: ['OUTDOOR', 'TEAM'],
      isPopular: true,
      popularityScore: 9.7,
    ),
    SportModel(
      id: 'badminton',
      name: 'Badminton',
      slug: 'badminton',
      iconName: 'sports_tennis_rounded',
      description:
          'Book synthetic & wooden indoor courts, find personal coaches and join weekend games.',
      categories: ['INDOOR', 'RACKET', 'INDIVIDUAL'],
      isPopular: true,
      popularityScore: 9.5,
    ),
    SportModel(
      id: 'tennis',
      name: 'Tennis',
      slug: 'tennis',
      iconName: 'sports_tennis_rounded',
      description:
          'Find clay, hard & synthetic tennis courts, academy sessions and sparring partners.',
      categories: ['OUTDOOR', 'RACKET', 'INDIVIDUAL'],
      isPopular: true,
      popularityScore: 8.9,
    ),
    SportModel(
      id: 'basketball',
      name: 'Basketball',
      slug: 'basketball',
      iconName: 'sports_basketball_rounded',
      description:
          'Discover indoor wooden courts, outdoor hoops, pickup games and basketball academies.',
      categories: ['INDOOR', 'OUTDOOR', 'TEAM'],
      isPopular: true,
      popularityScore: 8.8,
    ),
    SportModel(
      id: 'volleyball',
      name: 'Volleyball',
      slug: 'volleyball',
      iconName: 'sports_volleyball_rounded',
      description:
          'Find beach and indoor volleyball courts, join local clubs and tournament fixtures.',
      categories: ['INDOOR', 'OUTDOOR', 'TEAM'],
      isPopular: true,
      popularityScore: 8.2,
    ),
    SportModel(
      id: 'swimming',
      name: 'Swimming',
      slug: 'swimming',
      iconName: 'pool_rounded',
      description:
          'Book temperature-controlled pools, professional swimming coaches and lap slots.',
      categories: ['WATER', 'INDIVIDUAL', 'FITNESS'],
      isPopular: false,
      popularityScore: 8.0,
    ),
    SportModel(
      id: 'table_tennis',
      name: 'Table Tennis',
      slug: 'table-tennis',
      iconName: 'sports_kabaddi_rounded',
      description:
          'Find indoor table tennis clubs, ITTF approved tables and coaching centers.',
      categories: ['INDOOR', 'RACKET', 'INDIVIDUAL'],
      isPopular: false,
      popularityScore: 7.8,
    ),
    SportModel(
      id: 'pickleball',
      name: 'Pickleball',
      slug: 'pickleball',
      iconName: 'sports_tennis_rounded',
      description:
          'The fastest growing racket sport. Book dedicated courts, paddles and intro sessions.',
      categories: ['OUTDOOR', 'RACKET', 'INDIVIDUAL'],
      isPopular: true,
      popularityScore: 9.1,
    ),
    SportModel(
      id: 'athletics',
      name: 'Athletics',
      slug: 'athletics',
      iconName: 'directions_run_rounded',
      description:
          'Find synthetic track grounds, sprint coaches and endurance running clubs.',
      categories: ['OUTDOOR', 'INDIVIDUAL', 'FITNESS'],
      isPopular: false,
      popularityScore: 7.5,
    ),
    SportModel(
      id: 'kabaddi',
      name: 'Kabaddi',
      slug: 'kabaddi',
      iconName: 'sports_kabaddi_rounded',
      description:
          'High-intensity contact team sport played on standard mat or circular field.',
      categories: ['INDOOR', 'OUTDOOR', 'TEAM', 'COMBAT'],
      isPopular: true,
      popularityScore: 9.3,
    ),
    SportModel(
      id: 'kho_kho',
      name: 'Kho-Kho',
      slug: 'kho-kho',
      iconName: 'directions_run_rounded',
      description:
          'Traditional tag team sport played between two teams of 12 players (9 on field, 3 runners/chasers).',
      categories: ['OUTDOOR', 'INDOOR', 'TEAM'],
      isPopular: true,
      popularityScore: 9.0,
    ),
    SportModel(
      id: 'hockey',
      name: 'Hockey',
      slug: 'hockey',
      iconName: 'sports_hockey_rounded',
      description:
          'Field hockey played with sticks and ball on synthetic water-based turf.',
      categories: ['OUTDOOR', 'TEAM'],
      isPopular: true,
      popularityScore: 8.5,
    ),
    SportModel(
      id: 'chess',
      name: 'Chess',
      slug: 'chess',
      iconName: 'games_rounded',
      description:
          'Strategic board game of tactics, Classical, Rapid and Blitz chess.',
      categories: ['INDOOR', 'INDIVIDUAL'],
      isPopular: false,
      popularityScore: 8.1,
    ),
    SportModel(
      id: 'squash',
      name: 'Squash',
      slug: 'squash',
      iconName: 'sports_handball_rounded',
      description:
          'Book glass-back indoor squash courts, solo practice slots and elite trainers.',
      categories: ['INDOOR', 'RACKET', 'INDIVIDUAL'],
      isPopular: false,
      popularityScore: 7.3,
    ),
  ];

  @override
  Future<List<SportModel>> getAllSports() async {
    await Future.delayed(const Duration(milliseconds: 100));
    return _sportsList;
  }

  @override
  Future<List<SportModel>> getPopularSports() async {
    await Future.delayed(const Duration(milliseconds: 100));
    return _sportsList.where((s) => s.isPopular).toList();
  }

  @override
  Future<List<SportModel>> searchSports(String query) async {
    await Future.delayed(const Duration(milliseconds: 100));
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return _sportsList;
    return _sportsList.where((s) {
      return s.name.toLowerCase().contains(q) ||
          s.description.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Future<List<SportModel>> filterSports(String category) async {
    await Future.delayed(const Duration(milliseconds: 100));
    if (category.toUpperCase() == 'ALL') return _sportsList;
    return _sportsList
        .where((s) => s.categories.contains(category.toUpperCase()))
        .toList();
  }

  @override
  Future<SportModel?> getSportById(String id) async {
    await Future.delayed(const Duration(milliseconds: 100));
    final normId = id.trim().toLowerCase().replaceAll('-', '_');
    try {
      return _sportsList.firstWhere(
        (s) => s.id == normId || s.slug == id.trim().toLowerCase(),
      );
    } catch (_) {
      return null;
    }
  }
}
