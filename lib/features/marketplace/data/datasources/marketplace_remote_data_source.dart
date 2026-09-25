import '../../../../core/network/api_client.dart';
import '../../domain/entities/cart_item.dart';
import '../../domain/entities/marketplace_enums.dart';
import '../../domain/entities/marketplace_order.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/product_filter.dart';
import '../../domain/entities/product_image.dart';
import '../../domain/entities/product_variant.dart';
import '../../domain/entities/shipping_address.dart';
import 'marketplace_local_data_source.dart';

abstract class MarketplaceRemoteDataSource {
  Future<List<Product>> getProducts({ProductFilter? filter});
  Future<Product?> getProductById(String id);
  Future<List<CartItem>> getCart(String userId);
  Future<List<CartItem>> addToCart({
    required String userId,
    required String productId,
    String? variantId,
    required int quantity,
  });
  Future<MarketplaceOrder> createOrder({
    required String userId,
    required List<CartItem> items,
    required ShippingAddress shippingAddress,
    required String paymentMethod,
  });
  Future<List<MarketplaceOrder>> getOrders({String? userId, MarketplaceOrderStatus? status});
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
      if (res['data'] is Map && (res['data'] as Map)['data'] is List) {
        return (res['data'] as Map)['data'] as List;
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

  @override
  Future<List<Product>> getProducts({ProductFilter? filter}) async {
    try {
      final response = await _apiClient.get(
        '/marketplace/products',
        queryParameters: {
          if (filter?.categoryId != null) 'category': filter!.categoryId,
          if (filter?.searchQuery != null && filter!.searchQuery!.isNotEmpty)
            'search': filter.searchQuery,
        },
      );

      final rawList = _unwrapList(response);
      if (rawList.isNotEmpty) {
        return rawList.whereType<Map>().map((item) {
          final json = Map<String, dynamic>.from(item);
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
            slug: (json['slug'] ?? title.toLowerCase().replaceAll(' ', '-')).toString(),
            description: (json['description'] ?? 'High quality sports equipment.').toString(),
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
            createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
            updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? '') ?? DateTime.now(),
          );
        }).toList();
      }
    } catch (_) {}

    return super.getProducts(filter: filter);
  }

  @override
  Future<MarketplaceOrder> createOrder({
    required String userId,
    required List<CartItem> items,
    required ShippingAddress shippingAddress,
    required String paymentMethod,
  }) async {
    try {
      final payload = {
        'items': items.map((i) => {
          'productId': i.productId,
          'quantity': i.quantity,
          'price': i.unitPriceInPaise / 100.0,
        }).toList(),
        'totalAmount': items.fold<double>(0.0, (sum, i) => sum + i.subtotalInRupees),
        'shippingAddress': {
          'address': shippingAddress.addressLine1,
          'city': shippingAddress.city,
          'state': shippingAddress.state,
          'postalCode': shippingAddress.postalCode,
        },
        'paymentMethod': paymentMethod,
      };

      final res = await _apiClient.post('/marketplace/orders', data: payload);
      final obj = _unwrapObject(res);
      if (obj != null) {
        final id = (obj['id'] ?? 'ord_${DateTime.now().millisecondsSinceEpoch}').toString();
        final totalNum = (obj['totalAmount'] as num?)?.toDouble() ?? 0.0;
        final totalInPaise = (totalNum * 100).toInt();

        return MarketplaceOrder(
          id: id,
          orderNumber: 'ORD-${id.length > 6 ? id.substring(0, 6).toUpperCase() : id.toUpperCase()}',
          userId: userId,
          items: items.map((ci) => MarketplaceOrderItem(
            id: 'item_${ci.id}',
            orderId: id,
            sellerId: ci.sellerId,
            productId: ci.productId,
            variantId: ci.variantId,
            productNameSnapshot: ci.productSnapshot.name,
            productImageSnapshot: ci.productSnapshot.images.firstOrNull?.url ?? '',
            unitPriceInPaise: ci.unitPriceInPaise,
            quantity: ci.quantity,
          )).toList(),
          shippingAddress: shippingAddress,
          subtotalInPaise: totalInPaise,
          discountInPaise: 0,
          deliveryFeeInPaise: 0,
          taxInPaise: 0,
          totalInPaise: totalInPaise,
          paymentId: 'pay_${DateTime.now().millisecondsSinceEpoch}',
          paymentStatus: MarketplacePaymentStatus.paid,
          orderStatus: MarketplaceOrderStatus.processing,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
      }
    } catch (_) {}

    final totalInPaise = items.fold<int>(0, (sum, i) => sum + i.subtotalInPaise);
    final fallbackOrder = MarketplaceOrder(
      id: 'ord_${DateTime.now().millisecondsSinceEpoch}',
      orderNumber: 'ORD-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      userId: userId,
      items: items.map((ci) => MarketplaceOrderItem(
        id: 'item_${ci.id}',
        orderId: 'ord_${DateTime.now().millisecondsSinceEpoch}',
        sellerId: ci.sellerId,
        productId: ci.productId,
        variantId: ci.variantId,
        productNameSnapshot: ci.productSnapshot.name,
        productImageSnapshot: ci.productSnapshot.images.firstOrNull?.url ?? '',
        unitPriceInPaise: ci.unitPriceInPaise,
        quantity: ci.quantity,
      )).toList(),
      shippingAddress: shippingAddress,
      subtotalInPaise: totalInPaise,
      discountInPaise: 0,
      deliveryFeeInPaise: 0,
      taxInPaise: 0,
      totalInPaise: totalInPaise,
      paymentId: 'pay_local',
      paymentStatus: MarketplacePaymentStatus.paid,
      orderStatus: MarketplaceOrderStatus.confirmed,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    return saveOrder(fallbackOrder);
  }

  @override
  Future<List<MarketplaceOrder>> getOrders({
    String? userId,
    MarketplaceOrderStatus? status,
  }) async {
    try {
      final res = await _apiClient.get('/marketplace/orders');
      final rawList = _unwrapList(res);
      if (rawList.isNotEmpty) {
        return rawList.whereType<Map>().map<MarketplaceOrder>((o) {
          final id = (o['id'] ?? '').toString();
          final totalNum = (o['totalAmount'] as num?)?.toDouble() ?? 0.0;
          final totalInPaise = (totalNum * 100).toInt();

          return MarketplaceOrder(
            id: id,
            orderNumber: 'ORD-${id.length > 6 ? id.substring(0, 6).toUpperCase() : id.toUpperCase()}',
            userId: userId ?? 'current_user',
            items: const [],
            shippingAddress: const ShippingAddress(
              id: 'addr_1',
              userId: 'current_user',
              name: 'Customer',
              phone: '+91 9999999999',
              addressLine1: 'Main Street',
              city: 'Mumbai',
              state: 'Maharashtra',
              postalCode: '400001',
              country: 'India',
              isDefault: true,
            ),
            subtotalInPaise: totalInPaise,
            discountInPaise: 0,
            deliveryFeeInPaise: 0,
            taxInPaise: 0,
            totalInPaise: totalInPaise,
            paymentId: 'pay_online',
            paymentStatus: MarketplacePaymentStatus.paid,
            orderStatus: MarketplaceOrderStatus.processing,
            createdAt: DateTime.tryParse(o['createdAt']?.toString() ?? '') ?? DateTime.now(),
            updatedAt: DateTime.now(),
          );
        }).toList();
      }
    } catch (_) {}

    return super.getOrders(userId: userId ?? 'default_user', status: status);
  }
}
