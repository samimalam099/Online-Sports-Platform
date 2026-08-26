import 'marketplace_enums.dart';

class ProductFilter {
  final String? sportId;
  final String? categoryId;
  final String? brand;
  final double? minPrice;
  final double? maxPrice;
  final double? minRating;
  final bool stockOnly;
  final bool discountOnly;
  final String? searchQuery;
  final ProductSortOption sortOption;

  const ProductFilter({
    this.sportId,
    this.categoryId,
    this.brand,
    this.minPrice,
    this.maxPrice,
    this.minRating,
    this.stockOnly = false,
    this.discountOnly = false,
    this.searchQuery,
    this.sortOption = ProductSortOption.recommended,
  });

  ProductFilter copyWith({
    String? sportId,
    String? categoryId,
    String? brand,
    double? minPrice,
    double? maxPrice,
    double? minRating,
    bool? stockOnly,
    bool? discountOnly,
    String? searchQuery,
    ProductSortOption? sortOption,
  }) {
    return ProductFilter(
      sportId: sportId ?? this.sportId,
      categoryId: categoryId ?? this.categoryId,
      brand: brand ?? this.brand,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      minRating: minRating ?? this.minRating,
      stockOnly: stockOnly ?? this.stockOnly,
      discountOnly: discountOnly ?? this.discountOnly,
      searchQuery: searchQuery ?? this.searchQuery,
      sortOption: sortOption ?? this.sortOption,
    );
  }

  bool get isEmpty =>
      sportId == null &&
      categoryId == null &&
      brand == null &&
      minPrice == null &&
      maxPrice == null &&
      minRating == null &&
      !stockOnly &&
      !discountOnly &&
      (searchQuery == null || searchQuery!.isEmpty) &&
      sortOption == ProductSortOption.recommended;
}
