import 'sport_category.dart';

class SportEntity {
  final String id;
  final String name;
  final String slug;
  final String iconName;
  final String? imageUrl;
  final String description;
  final List<SportCategory> categories;
  final bool isPopular;
  final bool isActive;
  final double popularityScore;

  const SportEntity({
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

  SportEntity copyWith({
    String? id,
    String? name,
    String? slug,
    String? iconName,
    String? imageUrl,
    String? description,
    List<SportCategory>? categories,
    bool? isPopular,
    bool? isActive,
    double? popularityScore,
  }) {
    return SportEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      iconName: iconName ?? this.iconName,
      imageUrl: imageUrl ?? this.imageUrl,
      description: description ?? this.description,
      categories: categories ?? this.categories,
      isPopular: isPopular ?? this.isPopular,
      isActive: isActive ?? this.isActive,
      popularityScore: popularityScore ?? this.popularityScore,
    );
  }
}
