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
    return SportModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      slug: (json['slug'] ?? '').toString(),
      iconName: icon,
      imageUrl: img,
      description: (json['description'] ?? '').toString(),
      categories: (json['categories'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          (json['isTeamSport'] == true ? ['TEAM', 'OUTDOOR'] : ['INDIVIDUAL']),
      isPopular: json['isPopular'] as bool? ?? false,
      isActive: json['isActive'] as bool? ?? true,
      popularityScore: (json['popularityScore'] as num?)?.toDouble() ?? 0.0,
    );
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
