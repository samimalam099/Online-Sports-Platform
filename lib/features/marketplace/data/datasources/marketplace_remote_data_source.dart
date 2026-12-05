import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/utils/image_url_helper.dart';
import '../../../payments/presentation/utils/razorpay_wallet_topup.dart';
import '../../domain/entities/brand.dart';
import '../../domain/entities/cart_item.dart';
import '../../domain/entities/marketplace_category.dart';
import '../../domain/entities/marketplace_enums.dart';
import '../../domain/entities/marketplace_order.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/product_filter.dart';
import '../../domain/entities/product_image.dart';
import '../../domain/entities/product_review.dart';
import '../../domain/entities/product_specification.dart';
import '../../domain/entities/product_variant.dart';
import '../../domain/entities/return_request.dart';
import '../../domain/entities/shipping_address.dart';
import '../../domain/entities/wishlist_item.dart';
import '../../domain/entities/inventory_item.dart';
import '../../domain/entities/marketplace_analytics.dart';
import '../../domain/entities/seller_order.dart';
import 'marketplace_local_data_source.dart';

abstract class MarketplaceRemoteDataSource extends MarketplaceLocalDataSource {
  @override
  Future<List<MarketplaceCategory>> getCategories();
  @override
  Future<List<Brand>> getBrands();
  @override
  Future<List<Product>> getProducts({ProductFilter? filter});
  @override
  Future<Product?> getProductById(String id);
  @override
  Future<List<CartItem>> getCart(String userId);
  @override
  Future<List<CartItem>> addToCart({
    required String userId,
    required String productId,
    String? variantId,
    required int quantity,
  });
  @override
  Future<List<CartItem>> updateCartQuantity({
    required String userId,
    required String cartItemId,
    required int quantity,
  });
  @override
  Future<List<CartItem>> removeFromCart({
    required String userId,
    required String cartItemId,
  });
  @override
  Future<void> clearCart(String userId);
  @override
  Future<List<WishlistItem>> getWishlist(String userId);
  @override
  Future<List<WishlistItem>> addToWishlist({
    required String userId,
    required String productId,
  });
  @override
  Future<List<WishlistItem>> removeFromWishlist({
    required String userId,
    required String productId,
  });
  Future<bool> isInWishlist({
    required String userId,
    required String productId,
  });
  @override
  Future<List<ShippingAddress>> getAddresses(String userId);
  @override
  Future<ShippingAddress> addAddress(ShippingAddress address);
  @override
  Future<void> deleteAddress(String addressId);
  Future<Map<String, dynamic>> checkPincode(String pincode);
  Future<Map<String, dynamic>> calculateCheckout({
    required List<CartItem> items,
    String? postalCode,
    String? couponCode,
    bool useWallet = false,
  });
  Future<MarketplaceOrder> createOrder({
    required String userId,
    required List<CartItem> items,
    required ShippingAddress shippingAddress,
    required String paymentMethod,
    String? couponCode,
    bool useWallet = false,
  });
  @override
  Future<List<MarketplaceOrder>> getOrders({
    required String userId,
    MarketplaceOrderStatus? status,
  });
  @override
  Future<MarketplaceOrder?> getOrderById(String orderId);
  Future<MarketplaceOrder> cancelOrder({
    required String orderId,
    required String reason,
  });
  @override
  Future<ReturnRequest> requestReturn({
    required String orderId,
    required String orderItemId,
    required String userId,
    required String reason,
    required int refundAmountInPaise,
    String? comments,
    String requestType = 'RETURN',
  });
  @override
  Future<List<ProductReview>> getProductReviews(String productId);
  @override
  Future<ProductReview> addProductReview(ProductReview review);
  @override
  Future<MarketplaceAnalytics> getMarketplaceAnalytics(String sellerId);
  @override
  Future<List<SellerOrder>> getSellerOrders(String sellerId);
  @override
  Future<List<InventoryItem>> getSellerInventory(String sellerId);
  @override
  Future<SellerOrder?> updateSellerOrderStatus({
    required String sellerOrderId,
    required MarketplaceOrderStatus status,
    String? courierName,
    String? trackingNumber,
  });
}

class MarketplaceRemoteDataSourceImpl extends MarketplaceLocalDataSource
    implements MarketplaceRemoteDataSource {
  final ApiClient _apiClient;

  MarketplaceRemoteDataSourceImpl(this._apiClient) : super();

  List<dynamic> _unwrapList(dynamic res) {
    if (res == null) return [];
    if (res is List) return res;
    if (res is Map) {
      if (res['data'] is List) return res['data'] as List;
      if (res['data'] is Map) {
        final inner = res['data'] as Map;
        if (inner['data'] is List) return inner['data'] as List;
        if (inner['items'] is List) return inner['items'] as List;
      }
    }
    return [];
  }

  Map<String, dynamic>? _unwrapObject(dynamic res) {
    if (res == null || res is! Map) return null;
    var current = Map<String, dynamic>.from(res);
    while (current.containsKey('data') && current['data'] is Map) {
      current = Map<String, dynamic>.from(current['data'] as Map);
    }
    return current;
  }

  Product _mapProduct(Map<String, dynamic> json) {
    final id = (json['id'] ?? '').toString();
    final name = (json['name'] ?? 'Product').toString();
    final brand = (json['brand'] ?? 'Playxera').toString();
    final category = (json['category'] ?? 'Sports').toString();
    final desc = (json['description'] ?? 'High quality sports gear').toString();
    final priceNum = (json['price'] as num?)?.toDouble() ?? 0.0;
    final priceInPaise = (priceNum * 100).round();

    final originalNum = (json['originalPrice'] as num?)?.toDouble();
    final compareAtPriceInPaise =
        originalNum != null ? (originalNum * 100).round() : null;

    final stock = (json['stock'] as num?)?.toInt() ?? 0;
    final rating = (json['rating'] as num?)?.toDouble() ?? 4.8;
    final reviewCount = (json['reviewCount'] as num?)?.toInt() ?? 0;

    // Images
    final images = <ProductImage>[];
    if (json['images'] is List) {
      final imgList = json['images'] as List;
      for (var i = 0; i < imgList.length; i++) {
        final url = ImageUrlHelper.normalize(imgList[i]?.toString());
        images.add(ProductImage(
          id: 'img_${id}_$i',
          productId: id,
          url: url,
          sortOrder: i,
        ));
      }
    }
    if (images.isEmpty && json['imageUrl'] != null) {
      images.add(ProductImage(
        id: 'img_${id}_0',
        productId: id,
        url: ImageUrlHelper.normalize(json['imageUrl']?.toString()),
        sortOrder: 0,
      ));
    }
    if (images.isEmpty) {
      images.add(ProductImage(
        id: 'img_${id}_placeholder',
        productId: id,
        url: 'https://images.unsplash.com/photo-1540747913346-19e32dc3e97e?w=800',
        sortOrder: 0,
      ));
    }

    // Variants
    final variants = <ProductVariant>[];
    if (json['variants'] is List) {
      final varList = json['variants'] as List;
      for (final v in varList) {
        if (v is Map) {
          final vMap = Map<String, dynamic>.from(v);
          final vPriceNum = (vMap['price'] as num?)?.toDouble() ?? priceNum;
          final vStock = (vMap['stock'] as num?)?.toInt() ?? stock;
          final vAttrs = <String, String>{};
          if (vMap['attributes'] is Map) {
            (vMap['attributes'] as Map).forEach((key, val) {
              vAttrs[key.toString()] = val.toString();
            });
          } else {
            vAttrs['Variant'] = (vMap['name'] ?? 'Standard').toString();
          }

          variants.add(ProductVariant(
            id: (vMap['id'] ?? 'v_${id}_${variants.length}').toString(),
            productId: id,
            sku: (vMap['sku'] ?? 'SKU-$id').toString(),
            name: (vMap['name'] ?? 'Variant').toString(),
            attributes: vAttrs,
            priceInPaise: (vPriceNum * 100).round(),
            compareAtPriceInPaise: compareAtPriceInPaise,
            stockQuantity: vStock,
            isAvailable: vStock > 0 && vMap['isAvailable'] != false,
          ));
        }
      }
    }

    if (variants.isEmpty) {
      variants.add(ProductVariant(
        id: 'v_std_$id',
        productId: id,
        sku: (json['sku'] ?? 'SKU-$id').toString(),
        name: 'Standard',
        attributes: const {'Option': 'Standard'},
        priceInPaise: priceInPaise,
        compareAtPriceInPaise: compareAtPriceInPaise,
        stockQuantity: stock,
        isAvailable: stock > 0,
      ));
    }

    // Specifications
    final specifications = <ProductSpecification>[];
    if (json['specifications'] is Map) {
      (json['specifications'] as Map).forEach((k, v) {
        specifications.add(ProductSpecification(
          productId: id,
          key: k.toString(),
          value: v.toString(),
        ));
      });
    }

    return Product(
      id: id,
      sellerId: (json['sellerId'] ?? 'seller_playxera').toString(),
      categoryId: category.toLowerCase().replaceAll(' ', '_'),
      sportId: category.toLowerCase().replaceAll(' ', '_'),
      brandId: brand.toLowerCase().replaceAll(' ', '_'),
      name: name,
      slug: (json['slug'] ?? id).toString(),
      description: desc,
      brand: brand,
      images: images,
      variants: variants,
      specifications: specifications,
      priceInPaise: priceInPaise,
      compareAtPriceInPaise: compareAtPriceInPaise,
      rating: rating,
      reviewCount: reviewCount,
      stockStatus: stock > 0 ? StockStatus.inStock : StockStatus.outOfStock,
      status: ProductStatus.active,
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? '') ?? DateTime.now(),
    );
  }

  // ==========================================
  // 1. PRODUCTS
  // ==========================================

  @override
  Future<List<Product>> getProducts({ProductFilter? filter}) async {
    try {
      final queryParams = <String, dynamic>{};
      if (filter?.categoryId != null) queryParams['category'] = filter!.categoryId;
      if (filter?.sportId != null && queryParams['category'] == null) {
        queryParams['category'] = filter!.sportId;
      }
      if (filter?.brand != null) queryParams['brand'] = filter!.brand;
      if (filter?.searchQuery != null && filter!.searchQuery!.isNotEmpty) {
        queryParams['search'] = filter.searchQuery;
      }
      if (filter?.minPrice != null) queryParams['minPrice'] = filter!.minPrice! / 100.0;
      if (filter?.maxPrice != null) queryParams['maxPrice'] = filter!.maxPrice! / 100.0;
      if (filter?.minRating != null) queryParams['minRating'] = filter!.minRating;
      if (filter?.stockOnly == true) queryParams['inStock'] = 'true';

      if (filter?.sortOption != null) {
        switch (filter!.sortOption) {
          case ProductSortOption.priceLowToHigh:
            queryParams['sortBy'] = 'price_asc';
            break;
          case ProductSortOption.priceHighToLow:
            queryParams['sortBy'] = 'price_desc';
            break;
          case ProductSortOption.highestRated:
            queryParams['sortBy'] = 'rating';
            break;
          case ProductSortOption.mostPopular:
            queryParams['sortBy'] = 'popularity';
            break;
          case ProductSortOption.newest:
          default:
            queryParams['sortBy'] = 'newest';
            break;
        }
      }

      final res = await _apiClient.get(
        '/marketplace/products',
        queryParameters: queryParams,
      );

      final rawList = _unwrapList(res);
      final products = rawList
          .whereType<Map>()
          .map((m) => _mapProduct(Map<String, dynamic>.from(m)))
          .toList();
      cacheProducts(products);
      return products;
    } catch (_) {}

    return const <Product>[];
  }

  @override
  Future<List<MarketplaceCategory>> getCategories() async {
    try {
      final res = await _apiClient.get('/marketplace/products/categories');
      final rawList = _unwrapList(res);
      if (rawList.isNotEmpty) {
        return rawList.whereType<Map>().map<MarketplaceCategory>((m) {
          final id = m['id']?.toString() ?? '';
          final name = m['name']?.toString() ?? '';
          final icon = m['icon']?.toString() ?? 'sports';
          return MarketplaceCategory(
            id: id,
            name: name,
            slug: id.replaceAll('_', '-'),
            iconName: icon,
            sportId: id,
          );
        }).toList();
      }
    } catch (_) {}
    return const [];
  }

  @override
  Future<List<Brand>> getBrands() async {
    try {
      final res = await _apiClient.get('/marketplace/products/brands');
      final rawList = _unwrapList(res);
      if (rawList.isNotEmpty) {
        return rawList.whereType<Map>().map<Brand>((m) {
          final id = m['id']?.toString() ?? '';
          final name = m['name']?.toString() ?? '';
          return Brand(
            id: id,
            name: name,
            logo: '',
            description: '$name sports equipment and gear.',
          );
        }).toList();
      }
    } catch (_) {}
    return const [];
  }

  @override
  Future<Product?> getProductById(String id) async {
    try {
      final res = await _apiClient.get('/marketplace/products/$id');
      final obj = _unwrapObject(res);
      if (obj != null) {
        final p = _mapProduct(obj);
        cacheProduct(p);
        return p;
      }
    } catch (_) {}

    return null;
  }

  // ==========================================
  // 2. PINCODE SERVICEABILITY
  // ==========================================

  @override
  Future<Map<String, dynamic>> checkPincode(String pincode) async {
    try {
      final res = await _apiClient.get(
        '/marketplace/delivery/check-pincode',
        queryParameters: {'pincode': pincode},
      );
      final obj = _unwrapObject(res);
      if (obj != null) return obj;
    } catch (_) {}

    return {
      'serviceable': pincode.trim().length == 6,
      'estimatedDays': 4,
      'deliveryFee': 49,
      'message': 'Standard Delivery in 3-5 business days.',
    };
  }

  // ==========================================
  // 3. PERSISTENT CART
  // ==========================================

  @override
  Future<List<CartItem>> getCart(String userId) async {
    try {
      final res = await _apiClient.get(
        '/marketplace/cart',
        queryParameters: {'userId': userId},
      );

      final obj = _unwrapObject(res);
      if (obj != null && obj['items'] is List) {
        final list = obj['items'] as List;
        return list.whereType<Map>().map((m) {
          final itemMap = Map<String, dynamic>.from(m);
          final pMap = itemMap['product'] is Map ? Map<String, dynamic>.from(itemMap['product']) : <String, dynamic>{};
          final productSnapshot = _mapProduct(pMap.isNotEmpty ? pMap : {'id': itemMap['productId']});
          final unitPriceNum = (itemMap['unitPrice'] as num?)?.toDouble() ?? 0.0;
          final unitPriceInPaise = (unitPriceNum * 100).round();

          ProductVariant? variantSnapshot;
          final varId = itemMap['variantId']?.toString();
          if (varId != null) {
            variantSnapshot = productSnapshot.variants.cast<ProductVariant?>().firstWhere(
                  (v) => v?.id == varId,
                  orElse: () => ProductVariant(
                    id: varId,
                    productId: productSnapshot.id,
                    sku: 'SKU',
                    name: (itemMap['variantName'] ?? 'Variant').toString(),
                    attributes: const {'Size': 'Standard'},
                    priceInPaise: unitPriceInPaise,
                    stockQuantity: 10,
                    isAvailable: true,
                  ),
                );
          }

          return CartItem(
            id: (itemMap['id'] ?? '').toString(),
            cartId: userId,
            productId: (itemMap['productId'] ?? '').toString(),
            variantId: varId,
            sellerId: productSnapshot.sellerId,
            quantity: (itemMap['quantity'] as num?)?.toInt() ?? 1,
            unitPriceInPaise: unitPriceInPaise,
            productSnapshot: productSnapshot,
            variantSnapshot: variantSnapshot,
          );
        }).toList();
      }
    } catch (_) {}

    return const <CartItem>[];
  }

  @override
  Future<List<CartItem>> addToCart({
    required String userId,
    required String productId,
    String? variantId,
    required int quantity,
  }) async {
    try {
      await _apiClient.post(
        '/marketplace/cart',
        queryParameters: {'userId': userId},
        data: {
          'productId': productId,
          'variantId': variantId,
          'quantity': quantity,
        },
      );
      return await getCart(userId);
    } catch (_) {}

    return getCart(userId);
  }

  @override
  Future<List<CartItem>> updateCartQuantity({
    required String userId,
    required String cartItemId,
    required int quantity,
  }) async {
    try {
      await _apiClient.patch(
        '/marketplace/cart/$cartItemId',
        queryParameters: {'userId': userId},
        data: {'quantity': quantity},
      );
      return await getCart(userId);
    } catch (_) {}

    return getCart(userId);
  }

  @override
  Future<List<CartItem>> removeFromCart({
    required String userId,
    required String cartItemId,
  }) async {
    try {
      await _apiClient.delete(
        '/marketplace/cart/$cartItemId',
        queryParameters: {'userId': userId},
      );
      return await getCart(userId);
    } catch (_) {}

    return getCart(userId);
  }

  @override
  Future<void> clearCart(String userId) async {
    try {
      await _apiClient.delete(
        '/marketplace/cart',
        queryParameters: {'userId': userId},
      );
    } catch (_) {}
    
  }

  // ==========================================
  // 4. WISHLIST
  // ==========================================

  @override
  Future<List<WishlistItem>> getWishlist(String userId) async {
    try {
      final res = await _apiClient.get(
        '/marketplace/wishlist',
        queryParameters: {'userId': userId},
      );
      final rawList = _unwrapList(res);
      if (rawList.isNotEmpty) {
        return rawList.whereType<Map>().map<WishlistItem>((m) {
          final wMap = Map<String, dynamic>.from(m);
          final pMap = wMap['product'] is Map ? Map<String, dynamic>.from(wMap['product']) : <String, dynamic>{};
          return WishlistItem(
            userId: userId,
            productId: (wMap['productId'] ?? '').toString(),
            productSnapshot: _mapProduct(pMap.isNotEmpty ? pMap : {'id': wMap['productId']}),
            createdAt: DateTime.tryParse(wMap['createdAt']?.toString() ?? '') ?? DateTime.now(),
          );
        }).toList();
      }
    } catch (_) {}

    return const <WishlistItem>[];
  }

  @override
  Future<List<WishlistItem>> addToWishlist({
    required String userId,
    required String productId,
  }) async {
    try {
      await _apiClient.post(
        '/marketplace/wishlist',
        queryParameters: {'userId': userId},
        data: {'productId': productId},
      );
      return await getWishlist(userId);
    } catch (_) {}

    return getWishlist(userId);
  }

  @override
  Future<List<WishlistItem>> removeFromWishlist({
    required String userId,
    required String productId,
  }) async {
    try {
      await _apiClient.delete(
        '/marketplace/wishlist/$productId',
        queryParameters: {'userId': userId},
      );
      return await getWishlist(userId);
    } catch (_) {}

    return getWishlist(userId);
  }

  @override
  Future<bool> isInWishlist({
    required String userId,
    required String productId,
  }) async {
    final list = await getWishlist(userId);
    return list.any((w) => w.productId == productId);
  }

  // ==========================================
  // 5. ADDRESSES
  // ==========================================

  @override
  Future<List<ShippingAddress>> getAddresses(String userId) async {
    try {
      final res = await _apiClient.get(
        '/marketplace/addresses',
        queryParameters: {'userId': userId},
      );
      final rawList = _unwrapList(res);
      if (rawList.isNotEmpty) {
        return rawList.whereType<Map>().map((m) {
          final a = Map<String, dynamic>.from(m);
          return ShippingAddress(
            id: (a['id'] ?? '').toString(),
            userId: userId,
            name: (a['name'] ?? 'Customer').toString(),
            phone: (a['phone'] ?? '').toString(),
            addressLine1: (a['addressLine1'] ?? '').toString(),
            addressLine2: a['addressLine2']?.toString(),
            landmark: a['landmark']?.toString(),
            city: (a['city'] ?? '').toString(),
            state: (a['state'] ?? '').toString(),
            postalCode: (a['postalCode'] ?? '').toString(),
            country: (a['country'] ?? 'India').toString(),
            isDefault: a['isDefault'] == true,
            addressType: (a['addressType'] ?? 'HOME').toString(),
          );
        }).toList();
      }
    } catch (_) {}

    return const <ShippingAddress>[];
  }

  @override
  Future<ShippingAddress> addAddress(ShippingAddress address) async {
    try {
      final res = await _apiClient.post(
        '/marketplace/addresses',
        queryParameters: {'userId': address.userId},
        data: {
          'name': address.name,
          'phone': address.phone,
          'addressLine1': address.addressLine1,
          'addressLine2': address.addressLine2,
          'landmark': address.landmark,
          'city': address.city,
          'state': address.state,
          'postalCode': address.postalCode,
          'country': address.country,
          'isDefault': address.isDefault,
          'addressType': address.addressType,
        },
      );
      final obj = _unwrapObject(res);
      if (obj != null) {
        return ShippingAddress(
          id: (obj['id'] ?? address.id).toString(),
          userId: address.userId,
          name: (obj['name'] ?? address.name).toString(),
          phone: (obj['phone'] ?? address.phone).toString(),
          addressLine1: (obj['addressLine1'] ?? address.addressLine1).toString(),
          addressLine2: obj['addressLine2']?.toString(),
          landmark: obj['landmark']?.toString(),
          city: (obj['city'] ?? address.city).toString(),
          state: (obj['state'] ?? address.state).toString(),
          postalCode: (obj['postalCode'] ?? address.postalCode).toString(),
          country: (obj['country'] ?? address.country).toString(),
          isDefault: obj['isDefault'] == true,
          addressType: (obj['addressType'] ?? address.addressType).toString(),
        );
      }
    } catch (_) {}

    return address;
  }

  @override
  Future<void> deleteAddress(String addressId) async {
    try {
      await _apiClient.delete('/marketplace/addresses/$addressId');
    } catch (_) {}
    
  }

  // ==========================================
  // 6. CHECKOUT CALCULATION
  // ==========================================

  @override
  Future<Map<String, dynamic>> calculateCheckout({
    required List<CartItem> items,
    String? postalCode,
    String? couponCode,
    bool useWallet = false,
  }) async {
    try {
      final res = await _apiClient.post(
        '/marketplace/checkout/calculate',
        data: {
          'items': items.map((i) => {
            'productId': i.productId,
            'variantId': i.variantId,
            'quantity': i.quantity,
          }).toList(),
          'postalCode': postalCode,
          'couponCode': couponCode,
          'useWallet': useWallet,
        },
      );
      final obj = _unwrapObject(res);
      if (obj != null) return obj;
    } catch (_) {}

    final subtotal = items.fold<int>(0, (sum, i) => sum + i.subtotalInPaise);
    final delivery = subtotal >= 99900 ? 0 : 4900;
    return {
      'subtotal': subtotal / 100.0,
      'deliveryFee': delivery / 100.0,
      'couponDiscount': 0,
      'walletAmountApplied': 0,
      'finalPayableAmount': (subtotal + delivery) / 100.0,
    };
  }

  // ==========================================
  // 7. ORDER PLACEMENT & TRACKING
  // ==========================================

  MarketplaceOrderStatus _mapOrderStatus(String? status) {
    switch (status?.toUpperCase()) {
      case 'CONFIRMED':
        return MarketplaceOrderStatus.confirmed;
      case 'PACKED':
      case 'PROCESSING':
        return MarketplaceOrderStatus.processing;
      case 'SHIPPED':
      case 'OUT_FOR_DELIVERY':
        return MarketplaceOrderStatus.shipped;
      case 'DELIVERED':
        return MarketplaceOrderStatus.delivered;
      case 'CANCELLED':
        return MarketplaceOrderStatus.cancelled;
      case 'RETURN_REQUESTED':
      case 'RETURNED':
        return MarketplaceOrderStatus.returned;
      case 'REFUNDED':
        return MarketplaceOrderStatus.refunded;
      case 'PENDING':
      default:
        return MarketplaceOrderStatus.pending;
    }
  }

  String _mapStatusToString(MarketplaceOrderStatus status) {
    switch (status) {
      case MarketplaceOrderStatus.confirmed:
        return 'CONFIRMED';
      case MarketplaceOrderStatus.processing:
        return 'PROCESSING';
      case MarketplaceOrderStatus.shipped:
        return 'SHIPPED';
      case MarketplaceOrderStatus.delivered:
        return 'DELIVERED';
      case MarketplaceOrderStatus.cancelled:
        return 'CANCELLED';
      case MarketplaceOrderStatus.returned:
        return 'RETURNED';
      case MarketplaceOrderStatus.refunded:
        return 'REFUNDED';
      case MarketplaceOrderStatus.pending:
      default:
        return 'PENDING';
    }
  }

  MarketplaceOrder _mapOrder(Map<String, dynamic> o, String fallbackUserId) {
    final id = (o['id'] ?? '').toString();
    final orderNum = (o['orderNumber'] ?? 'ORD-$id').toString();
    final totalNum = (o['totalAmount'] as num?)?.toDouble() ?? 0.0;
    final totalInPaise = (totalNum * 100).round();
    final subtotalNum = (o['subtotal'] as num?)?.toDouble() ?? totalNum;
    final discountNum = (o['couponDiscount'] ?? o['discount'] as num?)?.toDouble() ?? 0.0;
    final deliveryNum = (o['deliveryFee'] as num?)?.toDouble() ?? 0.0;
    final taxNum = (o['tax'] as num?)?.toDouble() ?? 0.0;

    // Address
    ShippingAddress address;
    if (o['shippingAddress'] is Map) {
      final a = Map<String, dynamic>.from(o['shippingAddress'] as Map);
      address = ShippingAddress(
        id: 'addr_$id',
        userId: fallbackUserId,
        name: (a['name'] ?? 'Customer').toString(),
        phone: (a['phone'] ?? '').toString(),
        addressLine1: (a['addressLine1'] ?? a['address'] ?? 'Main Street').toString(),
        addressLine2: a['addressLine2']?.toString(),
        landmark: a['landmark']?.toString(),
        city: (a['city'] ?? 'Mumbai').toString(),
        state: (a['state'] ?? 'Maharashtra').toString(),
        postalCode: (a['postalCode'] ?? '400001').toString(),
        country: (a['country'] ?? 'India').toString(),
        addressType: (a['addressType'] ?? 'HOME').toString(),
        isDefault: true,
      );
    } else {
      address = ShippingAddress(
        id: 'addr_$id',
        userId: fallbackUserId,
        name: 'Customer',
        phone: '+91 9999999999',
        addressLine1: 'Main Street',
        city: 'Mumbai',
        state: 'Maharashtra',
        postalCode: '400001',
        country: 'India',
        addressType: 'HOME',
        isDefault: true,
      );
    }

    // Items
    final items = <MarketplaceOrderItem>[];
    if (o['items'] is List) {
      for (final i in o['items'] as List) {
        if (i is Map) {
          final iMap = Map<String, dynamic>.from(i);
          final uPriceNum = (iMap['unitPrice'] as num?)?.toDouble() ??
              (iMap['price'] as num?)?.toDouble() ??
              0.0;
          items.add(MarketplaceOrderItem(
            id: (iMap['id'] ?? 'item_${items.length}').toString(),
            orderId: id,
            productId: (iMap['productId'] ?? '').toString(),
            variantId: iMap['variantId']?.toString(),
            sellerId: (iMap['sellerId'] ?? 'seller_official').toString(),
            productNameSnapshot: (iMap['productName'] ?? iMap['product']?['name'] ?? 'Sports Gear').toString(),
            variantSnapshot: iMap['variantName']?.toString(),
            productImageSnapshot: ImageUrlHelper.normalize((iMap['productImage'] ?? iMap['product']?['imageUrl'] ?? '').toString()),
            quantity: (iMap['quantity'] as num?)?.toInt() ?? 1,
            unitPriceInPaise: (uPriceNum * 100).round(),
          ));
        }
      }
    }

    return MarketplaceOrder(
      id: id,
      orderNumber: orderNum,
      userId: (o['userId'] ?? fallbackUserId).toString(),
      items: items,
      shippingAddress: address,
      subtotalInPaise: (subtotalNum * 100).round(),
      discountInPaise: (discountNum * 100).round(),
      deliveryFeeInPaise: (deliveryNum * 100).round(),
      taxInPaise: (taxNum * 100).round(),
      totalInPaise: totalInPaise,
      paymentId: (o['gatewayPaymentId'] ?? o['paymentId'] ?? '').toString(),
      paymentStatus: _mapPaymentStatus(
        o['paymentStatus']?.toString(),
        o['refundStatus']?.toString(),
      ),
      orderStatus: _mapOrderStatus(o['status']?.toString()),
      cancellationReason: o['cancelReason']?.toString(),
      refundAmountInPaise: (((o['refundAmount'] as num?)?.toDouble() ?? 0.0) * 100).round(),
      refundStatus: o['refundStatus']?.toString(),
      walletAmountAppliedInPaise:
          (((o['walletAmountApplied'] as num?)?.toDouble() ?? 0.0) * 100).round(),
      paymentMethod: o['paymentMethod']?.toString(),
      createdAt: DateTime.tryParse(o['createdAt']?.toString() ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(o['updatedAt']?.toString() ?? '') ?? DateTime.now(),
    );
  }

  MarketplacePaymentStatus _mapPaymentStatus(String? status, String? refundStatus) {
    if (refundStatus?.toUpperCase() == 'REFUNDED') {
      return MarketplacePaymentStatus.refunded;
    }
    switch (status?.toUpperCase()) {
      case 'PAID':
        return MarketplacePaymentStatus.paid;
      case 'FAILED':
        return MarketplacePaymentStatus.failed;
      case 'REFUNDED':
        return MarketplacePaymentStatus.refunded;
      default:
        return MarketplacePaymentStatus.pending;
    }
  }

  @override
  Future<MarketplaceOrder> createOrder({
    required String userId,
    required List<CartItem> items,
    required ShippingAddress shippingAddress,
    required String paymentMethod,
    String? couponCode,
    bool useWallet = false,
  }) async {
    try {
      final payload = {
        'items': items.map((i) {
          final pid = i.productId.isNotEmpty ? i.productId : i.productSnapshot.id;
          return {
            'productId': pid,
            'variantId': i.variantId,
            'quantity': i.quantity,
          };
        }).toList(),
        'shippingAddress': {
          'name': shippingAddress.name,
          'phone': shippingAddress.phone,
          'addressLine1': shippingAddress.addressLine1,
          'addressLine2': shippingAddress.addressLine2,
          'landmark': shippingAddress.landmark,
          'city': shippingAddress.city,
          'state': shippingAddress.state,
          'postalCode': shippingAddress.postalCode,
          'country': shippingAddress.country,
          'addressType': shippingAddress.addressType,
        },
        'paymentMethod': paymentMethod,
        'couponCode': couponCode,
        'useWallet': useWallet || paymentMethod.toUpperCase() == 'WALLET',
      };

      final res = await _apiClient.post(
        '/marketplace/orders',
        queryParameters: {'userId': userId},
        data: payload,
      );

      final obj = _unwrapObject(res);
      if (obj == null) {
        throw StateError('Invalid order response from server');
      }

      var order = _mapOrder(obj, userId);

      // If backend returned a Razorpay gateway order, open Razorpay Checkout and verify server-side
      final gatewayOrder = res is Map ? res['gatewayOrder'] : null;
      if (gatewayOrder is Map) {
        final keyId = gatewayOrder['keyId']?.toString() ?? '';
        final gwOrderId = gatewayOrder['orderId']?.toString() ?? '';
        final amountPaise = (gatewayOrder['amountPaise'] as num?)?.toInt() ?? 0;

        try {
          final gwResult = await RazorpayWalletTopUp.openGatewayOrderCheckout(
            keyId: keyId,
            orderId: gwOrderId,
            amountPaise: amountPaise,
          );
          final verifyRes = await _apiClient.post(
            '/marketplace/orders/${order.id}/verify-payment',
            data: {
              'razorpayOrderId': gwResult['orderId'],
              'razorpayPaymentId': gwResult['paymentId'],
              'razorpaySignature': gwResult['signature'],
            },
          );
          final verifiedObj = _unwrapObject(verifyRes);
          if (verifiedObj != null) {
            order = _mapOrder(verifiedObj, userId);
          }
        } catch (e) {
          await _apiClient.post(
            '/marketplace/orders/${order.id}/payment-failed',
            data: {'reason': e.toString()},
          ).catchError((_) => <String, dynamic>{});
          rethrow;
        }
      }

      saveOrder(order);
      return order;
    } catch (e) {
      // Re-throw meaningful backend exceptions
      if (e is AppException) rethrow;
      rethrow;
    }
  }

  @override
  Future<List<MarketplaceOrder>> getOrders({
    required String userId,
    MarketplaceOrderStatus? status,
  }) async {
    try {
      final queryParams = <String, dynamic>{'userId': userId};
      if (status != null) queryParams['status'] = _mapStatusToString(status);

      final res = await _apiClient.get(
        '/marketplace/orders',
        queryParameters: queryParams,
      );

      final rawList = _unwrapList(res);
      if (rawList.isNotEmpty) {
        return rawList.whereType<Map>().map((m) => _mapOrder(Map<String, dynamic>.from(m), userId)).toList();
      }
    } catch (_) {}

    return const <MarketplaceOrder>[];
  }

  @override
  Future<MarketplaceOrder?> getOrderById(String orderId) async {
    try {
      final res = await _apiClient.get('/marketplace/orders/$orderId');
      final obj = _unwrapObject(res);
      if (obj != null) {
        return _mapOrder(obj, 'current_user');
      }
    } catch (_) {}

    return null;
  }

  @override
  Future<MarketplaceOrder> cancelOrder({
    required String orderId,
    required String reason,
  }) async {
    try {
      final res = await _apiClient.patch(
        '/marketplace/orders/$orderId/cancel',
        data: {'reason': reason},
      );
      final obj = _unwrapObject(res);
      if (obj != null) {
        return _mapOrder(obj, 'current_user');
      }
    } catch (_) {}

    final order = await getOrderById(orderId);
    if (order != null) {
      final updated = order.copyWith(
        orderStatus: MarketplaceOrderStatus.cancelled,
        cancellationReason: reason,
        updatedAt: DateTime.now(),
      );
      return updateOrder(updated);
    }
    throw Exception('Order not found');
  }

  @override
  Future<ReturnRequest> requestReturn({
    required String orderId,
    required String orderItemId,
    required String userId,
    required String reason,
    required int refundAmountInPaise,
    String? comments,
    String requestType = 'RETURN',
  }) async {
    try {
      final res = await _apiClient.post(
        '/marketplace/orders/$orderId/return',
        data: {
          'reason': reason,
          'requestType': requestType,
          'comments': comments,
        },
      );
      final obj = _unwrapObject(res);
      if (obj != null) {
        return ReturnRequest(
          id: (obj['id'] ?? 'ret_${DateTime.now().millisecondsSinceEpoch}').toString(),
          orderId: orderId,
          orderItemId: orderItemId,
          userId: userId,
          reason: reason,
          status: ReturnStatus.requested,
          refundAmountInPaise: refundAmountInPaise,
          requestedAt: DateTime.now(),
        );
      }
    } catch (_) {}

    return ReturnRequest(id: 'ret_${DateTime.now().millisecondsSinceEpoch}', orderId: orderId, orderItemId: orderItemId, userId: userId, reason: reason, status: ReturnStatus.requested, refundAmountInPaise: refundAmountInPaise, requestedAt: DateTime.now());
  }

  // ==========================================
  // 8. REVIEWS
  // ==========================================

  @override
  Future<List<ProductReview>> getProductReviews(String productId) async {
    try {
      final res = await _apiClient.get('/marketplace/products/$productId');
      final obj = _unwrapObject(res);
      if (obj != null && obj['reviews'] is List) {
        final list = obj['reviews'] as List;
        return list.whereType<Map>().map<ProductReview>((r) {
          final rMap = Map<String, dynamic>.from(r);
          return ProductReview(
            id: (rMap['id'] ?? '').toString(),
            productId: productId,
            userId: (rMap['userId'] ?? '').toString(),
            userName: (rMap['userName'] ?? 'Verified Buyer').toString(),
            rating: (rMap['rating'] as num?)?.toDouble() ?? 5.0,
            comment: (rMap['comment'] ?? '').toString(),
            isVerifiedPurchase: true,
            createdAt: DateTime.tryParse(rMap['createdAt']?.toString() ?? '') ?? DateTime.now(),
          );
        }).toList();
      }
    } catch (_) {}

    return const <ProductReview>[];
  }

  @override
  Future<ProductReview> addProductReview(ProductReview review) async {
    try {
      final res = await _apiClient.post(
        '/marketplace/products/${review.productId}/reviews',
        data: {
          'rating': review.rating.round(),
          'comment': review.comment,
        },
      );
      final obj = _unwrapObject(res);
      if (obj != null) {
        return ProductReview(
          id: (obj['id'] ?? review.id).toString(),
          productId: review.productId,
          userId: review.userId,
          userName: (obj['userName'] ?? review.userName).toString(),
          rating: (obj['rating'] as num?)?.toDouble() ?? review.rating,
          comment: (obj['comment'] ?? review.comment).toString(),
          isVerifiedPurchase: true,
          createdAt: DateTime.now(),
        );
      }
    } catch (_) {}

    return review;
  }

  @override
  Future<MarketplaceAnalytics> getMarketplaceAnalytics(String sellerId) async {
    try {
      final res = await _apiClient.get(
        '/marketplace/seller/analytics',
        queryParameters: {'sellerId': sellerId},
      );
      final obj = _unwrapObject(res);
      if (obj != null) {
        final topList = (obj['topProducts'] as List?) ?? [];
        return MarketplaceAnalytics(
          sellerId: sellerId,
          totalSalesInPaise: (obj['totalSalesInPaise'] as num?)?.toInt() ?? 0,
          totalOrdersCount: (obj['totalOrdersCount'] as num?)?.toInt() ?? 0,
          activeProductsCount: (obj['activeProductsCount'] as num?)?.toInt() ?? 0,
          lowStockCount: (obj['lowStockCount'] as num?)?.toInt() ?? 0,
          returnRequestsCount: (obj['returnRequestsCount'] as num?)?.toInt() ?? 0,
          conversionRatePercentage: (obj['conversionRatePercentage'] as num?)?.toDouble() ?? 4.5,
          returnRatePercentage: (obj['returnRatePercentage'] as num?)?.toDouble() ?? 1.2,
          topProducts: topList.whereType<Map>().map((tp) {
            final tpMap = Map<String, dynamic>.from(tp);
            return TopSellingProductSummary(
              productId: (tpMap['productId'] ?? '').toString(),
              productName: (tpMap['productName'] ?? 'Product').toString(),
              totalUnitsSold: (tpMap['totalUnitsSold'] as num?)?.toInt() ?? 0,
              totalRevenueInPaise: (tpMap['totalRevenueInPaise'] as num?)?.toInt() ?? 0,
            );
          }).toList(),
        );
      }
    } catch (_) {}

    return MarketplaceAnalytics(sellerId: sellerId, totalSalesInPaise: 0, totalOrdersCount: 0, activeProductsCount: 0, lowStockCount: 0, returnRequestsCount: 0, conversionRatePercentage: 0, returnRatePercentage: 0, topProducts: []);
  }

  @override
  Future<List<SellerOrder>> getSellerOrders(String sellerId) async {
    try {
      final res = await _apiClient.get(
        '/marketplace/seller/orders',
        queryParameters: {'sellerId': sellerId},
      );
      final list = _unwrapList(res);
      if (list.isNotEmpty) {
        return list.whereType<Map>().map((so) {
          final m = Map<String, dynamic>.from(so);
          final itemsList = (m['items'] as List?) ?? [];
          return SellerOrder(
            id: (m['id'] ?? '').toString(),
            orderId: (m['orderId'] ?? '').toString(),
            sellerId: sellerId,
            status: _mapOrderStatus(m['status']?.toString()),
            subtotalInPaise: (m['subtotalInPaise'] as num?)?.toInt() ?? 0,
            commissionInPaise: (m['commissionInPaise'] as num?)?.toInt() ?? 0,
            netAmountInPaise: (m['netAmountInPaise'] as num?)?.toInt() ?? 0,
            items: itemsList.whereType<Map>().map((i) {
              final iMap = Map<String, dynamic>.from(i);
              return SellerOrderItemSnapshot(
                variantId: (iMap['variantId'] ?? '').toString(),
                productName: (iMap['productName'] ?? 'Product').toString(),
                quantity: (iMap['quantity'] as num?)?.toInt() ?? 1,
                unitPriceInPaise: (iMap['unitPriceInPaise'] as num?)?.toInt() ?? 0,
                totalPriceInPaise: (iMap['totalPriceInPaise'] as num?)?.toInt() ?? 0,
              );
            }).toList(),
            createdAt: DateTime.tryParse(m['createdAt']?.toString() ?? '') ?? DateTime.now(),
          );
        }).toList();
      }
    } catch (_) {}

    return const <SellerOrder>[];
  }

  @override
  Future<List<InventoryItem>> getSellerInventory(String sellerId) async {
    try {
      final res = await _apiClient.get(
        '/marketplace/seller/inventory',
        queryParameters: {'sellerId': sellerId},
      );
      final list = _unwrapList(res);
      if (list.isNotEmpty) {
        return list.whereType<Map>().map((i) {
          final m = Map<String, dynamic>.from(i);
          return InventoryItem(
            id: (m['id'] ?? '').toString(),
            variantId: (m['variantId'] ?? m['id'] ?? '').toString(),
            quantity: (m['quantity'] as num?)?.toInt() ?? 0,
            reservedQuantity: (m['reservedQuantity'] as num?)?.toInt() ?? 0,
            lowStockThreshold: 5,
            updatedAt: DateTime.now(),
          );
        }).toList();
      }
    } catch (_) {}

    return const <InventoryItem>[];
  }

  @override
  Future<SellerOrder?> updateSellerOrderStatus({
    required String sellerOrderId,
    required MarketplaceOrderStatus status,
    String? courierName,
    String? trackingNumber,
  }) async {
    try {
      final res = await _apiClient.patch(
        '/marketplace/seller/orders/$sellerOrderId/status',
        data: {
          'status': _mapStatusToString(status),
          if (courierName != null) 'courierName': courierName,
          if (trackingNumber != null) 'trackingNumber': trackingNumber,
        },
      );
      final obj = _unwrapObject(res);
      if (obj != null) {
        return SellerOrder(
          id: sellerOrderId,
          orderId: sellerOrderId,
          sellerId: 'seller_playxera',
          status: status,
          subtotalInPaise: 0,
          commissionInPaise: 0,
          netAmountInPaise: 0,
          items: [],
          createdAt: DateTime.now(),
        );
      }
    } catch (_) {}

    return null;
  }
}
