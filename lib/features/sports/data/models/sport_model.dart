import '../../domain/entities/sport_category.dart';
import '../../domain/entities/sport_entity.dart';

class SportModel {
  final String id;
  final String name;
  final String slug;
  final String iconName;
  final String? imageUrl;
  final String description;
  final List<String> categories;
  final bool isPopular;
  final bool isActive;
  final double popularityScore;

  const SportModel({
    required this.id,
    required this.name,
    required this.slug,
    required this.iconName,
    this.imageUrl,
    required this.description,
    required this.categories,
    this.isPopular = false,
    this.isActive = true,
    this.popularityScore = 0.0,
  });

  factory SportModel.fromJson(Map<String, dynamic> json) {
    final icon = (json['iconName'] ?? json['icon'] ?? 'sports_soccer_rounded').toString();
    final img = json['imageUrl']?.toString();
    final name = (json['name'] ?? '').toString();
    final slug = (json['slug'] ?? '').toString();
    final backendCats = (json['categories'] as List<dynamic>?)
        ?.map((e) => e.toString())
        .where((e) => e.trim().isNotEmpty)
        .toList();
    final key = '${slug.toLowerCase()} ${name.toLowerCase()}';
    final categories = (backendCats != null && backendCats.isNotEmpty)
        ? backendCats
        : _inferCategories(key, json['isTeamSport'] == true);
    final isPopular = (json['isPopular'] as bool?) ?? _isTrendingSport(key);
    final score = (json['popularityScore'] as num?)?.toDouble() ??
        (isPopular ? 9.0 : 5.0);

    return SportModel(
      id: (json['id'] ?? '').toString(),
      name: name,
      slug: slug,
      iconName: icon,
      imageUrl: img,
      description: (json['description'] ?? '').toString(),
      categories: categories,
      isPopular: isPopular,
      isActive: json['isActive'] as bool? ?? true,
      popularityScore: score,
    );
  }

  static bool _isTrendingSport(String key) {
    const trending = [
      'cricket', 'football', 'badminton', 'kabaddi', 'basketball',
      'volleyball', 'tennis', 'table-tennis', 'table tennis', 'chess',
      'athletics', 'boxing', 'kho-kho', 'kho kho', 'pickleball',
    ];
    return trending.any(key.contains);
  }

  static List<String> _inferCategories(String key, bool backendIsTeam) {
    bool hasAny(List<String> terms) => terms.any(key.contains);

    final cats = <String>{};
    const teamTerms = [
      'cricket', 'football', 'basketball', 'volleyball', 'kabaddi',
      'kho-kho', 'kho kho', 'hockey', 'handball', 'rugby', 'baseball',
      'water-polo', 'water polo', 'dodgeball', 'tug', 'futsal', 'sepak',
    ];
    const individualTerms = [
      'archery', 'athletics', 'badminton', 'boxing', 'chess', 'carrom',
      'cycling', 'golf', 'gymnastic', 'judo', 'karate', 'mma', 'shooting',
      'skating', 'snooker', 'billiard', 'squash', 'swimming', 'table-tennis',
      'table tennis', 'taekwondo', 'tennis', 'weightlifting', 'wrestling',
      'yoga', 'running', 'marathon', 'bowling', 'climbing', 'motor', 'kart',
      'esport', 'e-sport', 'pickleball', 'padel', 'dart', 'fencing',
    ];
    const racketTerms = [
      'badminton', 'tennis', 'table-tennis', 'table tennis', 'squash',
      'pickleball', 'padel',
    ];
    const indoorTerms = [
      'badminton', 'basketball', 'boxing', 'chess', 'carrom', 'gymnastic',
      'judo', 'karate', 'mma', 'shooting', 'snooker', 'billiard', 'squash',
      'swimming', 'table-tennis', 'table tennis', 'taekwondo', 'weightlifting',
      'wrestling', 'yoga', 'bowling', 'esport', 'e-sport', 'handball', 'futsal',
      'dart', 'fencing',
    ];
    const waterTerms = ['swimming', 'water-polo', 'water polo', 'kayak', 'rowing'];
    const fitnessTerms = ['yoga', 'running', 'marathon', 'cycling', 'gymnastic', 'weightlifting'];

    if (hasAny(teamTerms)) {
      cats.add('TEAM');
    } else if (hasAny(individualTerms)) {
      cats.add('INDIVIDUAL');
    } else {
      cats.add(backendIsTeam ? 'TEAM' : 'INDIVIDUAL');
    }

    if (hasAny(racketTerms)) cats.add('RACKET');
    if (hasAny(waterTerms)) cats.add('WATER');
    if (hasAny(fitnessTerms)) cats.add('FITNESS');
    if (hasAny(indoorTerms)) {
      cats.add('INDOOR');
    } else {
      cats.add('OUTDOOR');
    }

    return cats.toList();
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'iconName': iconName,
      'imageUrl': imageUrl,
      'description': description,
      'categories': categories,
      'isPopular': isPopular,
      'isActive': isActive,
      'popularityScore': popularityScore,
    };
  }

  SportEntity toEntity() {
    return SportEntity(
      id: id,
      name: name,
      slug: slug,
      iconName: iconName,
      imageUrl: imageUrl,
      description: description,
      categories: categories.map((c) => SportCategoryX.fromString(c)).toList(),
      isPopular: isPopular,
      isActive: isActive,
      popularityScore: popularityScore,
    );
  }

  factory SportModel.fromEntity(SportEntity entity) {
    return SportModel(
      id: entity.id,
      name: entity.name,
      slug: entity.slug,
      iconName: entity.iconName,
      imageUrl: entity.imageUrl,
      description: entity.description,
      categories: entity.categories.map((c) => c.value).toList(),
      isPopular: entity.isPopular,
      isActive: entity.isActive,
      popularityScore: entity.popularityScore,
    );
  }
}
