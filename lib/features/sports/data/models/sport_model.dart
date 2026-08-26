import '../../domain/entities/sport_category.dart';
import '../../domain/entities/sport_entity.dart';

class SportModel {
  final String id;
  final String name;
  final String slug;
  final String iconName;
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
    required this.description,
    required this.categories,
    this.isPopular = false,
    this.isActive = true,
    this.popularityScore = 0.0,
  });

  factory SportModel.fromJson(Map<String, dynamic> json) {
    return SportModel(
      id: json['id'] as String,
      name: json['name'] as String,
      slug: json['slug'] as String,
      iconName: json['iconName'] as String,
      description: json['description'] as String,
      categories: (json['categories'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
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
      description: entity.description,
      categories: entity.categories.map((c) => c.value).toList(),
      isPopular: entity.isPopular,
      isActive: entity.isActive,
      popularityScore: entity.popularityScore,
    );
  }
}
