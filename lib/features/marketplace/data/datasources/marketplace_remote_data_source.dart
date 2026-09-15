import '../../../../core/network/api_client.dart';
import '../../domain/entities/marketplace_enums.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/product_image.dart';
import '../../domain/entities/product_variant.dart';

abstract class MarketplaceRemoteDataSource {
  Future<List<Product>> getProducts({String? category, String? search});
}

class MarketplaceRemoteDataSourceImpl implements MarketplaceRemoteDataSource {
  final ApiClient _apiClient;

  MarketplaceRemoteDataSourceImpl(this._apiClient);

  @override
  Future<List<Product>> getProducts({String? category, String? search}) async {
    final response = await _apiClient.get(
      '/marketplace/products',
      queryParameters: {
        if (category != null && category.isNotEmpty && category != 'all')
          'category': category,
        if (search != null && search.isNotEmpty) 'search': search,
      },
    );

    final rawList =
        response['data']?['data'] as List? ?? response['data'] as List? ?? [];
    return rawList.map((item) {
      final json = Map<String, dynamic>.from(item as Map);
      final priceNum = (json['price'] as num?)?.toDouble() ?? 0.0;
      final priceInPaise = (priceNum * 100).toInt();
      final imgUrl = (json['imageUrl'] ??
              json['image'] ??
              'https://images.unsplash.com/photo-1574629810360-7efbbe195018?w=800')
          .toString();
      final cat = (json['category'] ?? 'Sports').toString();
      final title = (json['name'] ?? 'Sports Product').toString();
      final id = (json['id'] ?? '').toString();

      return Product(
        id: id,
        sellerId: (json['sellerId'] ?? 'seller_1').toString(),
        categoryId: 'cat_${cat.toLowerCase()}',
        sportId: 'sp_${cat.toLowerCase()}',
        name: title,
        slug: (json['slug'] ?? title.toLowerCase().replaceAll(' ', '-'))
            .toString(),
        description:
            (json['description'] ?? 'High quality sports equipment.').toString(),
        brand: (json['brand'] ?? 'ProGear').toString(),
        images: [
          ProductImage(
            id: 'img_1',
            productId: id,
            url: imgUrl,
            sortOrder: 0,
          ),
        ],
        variants: [
          ProductVariant(
            id: 'v_1',
            productId: id,
            name: 'Standard',
            sku: 'SKU-${id.length > 4 ? id.substring(0, 4) : '0000'}',
            attributes: const {'Size': 'Standard'},
            priceInPaise: priceInPaise,
            stockQuantity: (json['stock'] as num?)?.toInt() ?? 20,
            isAvailable: true,
          ),
        ],
        priceInPaise: priceInPaise,
        rating: (json['rating'] as num?)?.toDouble() ?? 4.8,
        reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 25,
        stockStatus: StockStatus.inStock,
        status: ProductStatus.active,
        createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
            DateTime.now(),
        updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? '') ??
            DateTime.now(),
      );
    }).toList();
  }
}
