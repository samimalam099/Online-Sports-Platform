class MarketplaceCategory {
  final String id;
  final String name;
  final String slug;
  final String iconName;
  final String? image;
  final String? sportId;
  final String? parentCategoryId;
  final bool isActive;

  const MarketplaceCategory({
    required this.id,
    required this.name,
    required this.slug,
    required this.iconName,
    this.image,
    this.sportId,
    this.parentCategoryId,
    this.isActive = true,
  });

  bool get isSubCategory =>
      parentCategoryId != null && parentCategoryId!.isNotEmpty;
}
