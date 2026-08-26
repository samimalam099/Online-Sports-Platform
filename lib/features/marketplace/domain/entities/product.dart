import 'marketplace_enums.dart';
import 'product_image.dart';
import 'product_specification.dart';
import 'product_variant.dart';

class Product {
  final String id;
  final String sellerId;
  final String categoryId;
  final String sportId;
  final String brandId;
  final String name;
  final String slug;
  final String description;
  final String brand;
  final List<ProductImage> images;
  final List<ProductVariant> variants;
  final List<ProductSpecification> specifications;
  final int priceInPaise;
  final int? compareAtPriceInPaise;
  final String currency;
  final double rating;
  final int reviewCount;
  final StockStatus stockStatus;
  final ProductStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Product({
    required this.id,
    required this.sellerId,
    required this.categoryId,
    required this.sportId,
    this.brandId = '',
    required this.name,
    required this.slug,
    required this.description,
    required this.brand,
    required this.images,
    required this.variants,
    this.specifications = const [],
    required this.priceInPaise,
    this.compareAtPriceInPaise,
    this.currency = 'INR',
    required this.rating,
    required this.reviewCount,
    required this.stockStatus,
    this.status = ProductStatus.active,
    bool? isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isActive => status == ProductStatus.active;

  double get priceInRupees => priceInPaise / 100.0;
  double? get compareAtPriceInRupees =>
      compareAtPriceInPaise != null ? compareAtPriceInPaise! / 100.0 : null;

  int? get discountPercentage {
    if (compareAtPriceInPaise == null ||
        compareAtPriceInPaise! <= priceInPaise) {
      return null;
    }
    final diff = compareAtPriceInPaise! - priceInPaise;
    return ((diff / compareAtPriceInPaise!) * 100).round();
  }

  String get primaryImageUrl => images.isNotEmpty
      ? images.first.url
      : 'assets/images/product_placeholder.jpg';

  bool get hasVariants => variants.isNotEmpty;

  Product copyWith({
    String? id,
    String? sellerId,
    String? categoryId,
    String? sportId,
    String? brandId,
    String? name,
    String? slug,
    String? description,
    String? brand,
    List<ProductImage>? images,
    List<ProductVariant>? variants,
    List<ProductSpecification>? specifications,
    int? priceInPaise,
    int? compareAtPriceInPaise,
    String? currency,
    double? rating,
    int? reviewCount,
    StockStatus? stockStatus,
    ProductStatus? status,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Product(
      id: id ?? this.id,
      sellerId: sellerId ?? this.sellerId,
      categoryId: categoryId ?? this.categoryId,
      sportId: sportId ?? this.sportId,
      brandId: brandId ?? this.brandId,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      description: description ?? this.description,
      brand: brand ?? this.brand,
      images: images ?? this.images,
      variants: variants ?? this.variants,
      specifications: specifications ?? this.specifications,
      priceInPaise: priceInPaise ?? this.priceInPaise,
      compareAtPriceInPaise:
          compareAtPriceInPaise ?? this.compareAtPriceInPaise,
      currency: currency ?? this.currency,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      stockStatus: stockStatus ?? this.stockStatus,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
