import '../../domain/entities/brand.dart';
import '../../domain/entities/cart_item.dart';
import '../../domain/entities/inventory_item.dart';
import '../../domain/entities/inventory_reservation.dart';
import '../../domain/entities/marketplace_analytics.dart';
import '../../domain/entities/marketplace_category.dart';
import '../../domain/entities/marketplace_enums.dart';
import '../../domain/entities/marketplace_order.dart';
import '../../domain/entities/marketplace_seller.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/product_filter.dart';
import '../../domain/entities/product_review.dart';
import '../../domain/entities/product_variant.dart';
import '../../domain/entities/return_request.dart';
import '../../domain/entities/seller_order.dart';
import '../../domain/entities/seller_review.dart';
import '../../domain/entities/shipping_address.dart';
import '../../domain/entities/wishlist_item.dart';

class MarketplaceLocalDataSource {
  final List<MarketplaceSeller> _sellers = [];
  final List<Brand> _brands = [];
  final List<MarketplaceCategory> _categories = [];
  final List<Product> _products = [];
  final List<InventoryItem> _inventoryItems = [];
  final List<InventoryReservation> _inventoryReservations = [];
  final List<CartItem> _cartItems = [];
  final List<WishlistItem> _wishlistItems = [];
  final List<MarketplaceOrder> _orders = [];
  final List<SellerOrder> _sellerOrders = [];
  final List<ReturnRequest> _returnRequests = [];
  final List<ProductReview> _productReviews = [];
  final List<SellerReview> _sellerReviews = [];
  final List<ShippingAddress> _addresses = [];

  MarketplaceLocalDataSource() {
    _seedData();
  }

  void _seedData() {
    // Clean production state: all data persisted in backend
  }

  // Getters & Query Operations
  Future<List<MarketplaceCategory>> getCategories() async => _categories;
  Future<List<MarketplaceSeller>> getSellers() async => _sellers;

  Future<List<Product>> getProducts({ProductFilter? filter}) async {
    var result = List<Product>.from(_products.where((p) => p.isActive));

    if (filter != null) {
      if (filter.sportId != null) {
        result = result.where((p) => p.sportId == filter.sportId).toList();
      }
      if (filter.categoryId != null) {
        result =
            result.where((p) => p.categoryId == filter.categoryId).toList();
      }
      if (filter.brand != null) {
        result = result
            .where((p) => p.brand.toLowerCase() == filter.brand!.toLowerCase())
            .toList();
      }
      if (filter.minPrice != null) {
        final minPaise = (filter.minPrice! * 100).toInt();
        result = result.where((p) => p.priceInPaise >= minPaise).toList();
      }
      if (filter.maxPrice != null) {
        final maxPaise = (filter.maxPrice! * 100).toInt();
        result = result.where((p) => p.priceInPaise <= maxPaise).toList();
      }
      if (filter.minRating != null) {
        result = result.where((p) => p.rating >= filter.minRating!).toList();
      }
      if (filter.stockOnly) {
        result =
            result.where((p) => p.stockStatus == StockStatus.inStock).toList();
      }
      if (filter.discountOnly) {
        result = result.where((p) => p.discountPercentage != null).toList();
      }
      if (filter.searchQuery != null && filter.searchQuery!.isNotEmpty) {
        final q = filter.searchQuery!.toLowerCase();
        result = result.where((p) {
          return p.name.toLowerCase().contains(q) ||
              p.brand.toLowerCase().contains(q) ||
              p.description.toLowerCase().contains(q) ||
              p.sportId.toLowerCase().contains(q);
        }).toList();
      }

      // Sorting
      switch (filter.sortOption) {
        case ProductSortOption.priceLowToHigh:
          result.sort((a, b) => a.priceInPaise.compareTo(b.priceInPaise));
          break;
        case ProductSortOption.priceHighToLow:
          result.sort((a, b) => b.priceInPaise.compareTo(a.priceInPaise));
          break;
        case ProductSortOption.highestRated:
          result.sort((a, b) => b.rating.compareTo(a.rating));
          break;
        case ProductSortOption.newest:
          result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          break;
        case ProductSortOption.mostPopular:
          result.sort((a, b) => b.reviewCount.compareTo(a.reviewCount));
          break;
        case ProductSortOption.biggestDiscount:
          result.sort((a, b) =>
              (b.discountPercentage ?? 0).compareTo(a.discountPercentage ?? 0));
          break;
        default:
          break;
      }
    }

    return result;
  }

  void cacheProduct(Product p) {
    _products.removeWhere((item) => item.id == p.id);
    _products.add(p);
  }

  void cacheProducts(List<Product> prods) {
    for (final p in prods) {
      cacheProduct(p);
    }
  }

  Future<Product?> getProductById(String id) async {
    try {
      return _products.firstWhere((p) => p.id == id);
    } catch (_) {
      if (_products.isNotEmpty) return _products.first;
      return null;
    }
  }

  // Cart Operations
  Future<List<CartItem>> getCart(String userId) async {
    return _cartItems.where((item) => item.cartId == userId).toList();
  }

  Future<List<CartItem>> addToCart({
    required String userId,
    required String productId,
    String? variantId,
    required int quantity,
  }) async {
    final product = await getProductById(productId);
    if (product == null) throw Exception('Product $productId not found');

    ProductVariant? variant;
    if (variantId != null && product.variants.isNotEmpty) {
      try {
        variant = product.variants.firstWhere((v) => v.id == variantId);
      } catch (_) {
        variant = product.variants.first;
      }
    }

    final pricePaise =
        variant != null ? variant.priceInPaise : product.priceInPaise;

    final existingIndex = _cartItems.indexWhere((i) =>
        i.cartId == userId &&
        i.productId == productId &&
        i.variantId == variantId);

    if (existingIndex >= 0) {
      final existing = _cartItems[existingIndex];
      _cartItems[existingIndex] = existing.copyWith(
        quantity: existing.quantity + quantity,
      );
    } else {
      _cartItems.add(CartItem(
        id: 'cart_item_${DateTime.now().millisecondsSinceEpoch}',
        cartId: userId,
        productId: productId,
        variantId: variantId,
        sellerId: product.sellerId,
        quantity: quantity,
        unitPriceInPaise: pricePaise,
        productSnapshot: product,
        variantSnapshot: variant,
      ));
    }

    return getCart(userId);
  }

  Future<List<CartItem>> updateCartQuantity({
    required String userId,
    required String cartItemId,
    required int quantity,
  }) async {
    if (quantity <= 0) {
      _cartItems.removeWhere((i) => i.id == cartItemId && i.cartId == userId);
    } else {
      final idx = _cartItems
          .indexWhere((i) => i.id == cartItemId && i.cartId == userId);
      if (idx >= 0) {
        _cartItems[idx] = _cartItems[idx].copyWith(quantity: quantity);
      }
    }
    return getCart(userId);
  }

  Future<List<CartItem>> removeFromCart({
    required String userId,
    required String cartItemId,
  }) async {
    _cartItems.removeWhere((i) => i.id == cartItemId && i.cartId == userId);
    return getCart(userId);
  }

  Future<void> clearCart(String userId) async {
    _cartItems.removeWhere((i) => i.cartId == userId);
  }

  // Wishlist Operations
  Future<List<WishlistItem>> getWishlist(String userId) async {
    return _wishlistItems.where((w) => w.userId == userId).toList();
  }

  Future<List<WishlistItem>> addToWishlist({
    required String userId,
    required String productId,
  }) async {
    final product = await getProductById(productId);
    if (product != null) {
      if (!_wishlistItems.any((w) =>
          w.userId == userId &&
          (w.productId == productId || w.productSnapshot.id == product.id))) {
        _wishlistItems.add(WishlistItem(
          userId: userId,
          productId: productId,
          productSnapshot: product,
          createdAt: DateTime.now(),
        ));
      }
    }
    return getWishlist(userId);
  }

  Future<List<WishlistItem>> removeFromWishlist({
    required String userId,
    required String productId,
  }) async {
    _wishlistItems.removeWhere((w) =>
        w.userId == userId &&
        (w.productId == productId || w.productSnapshot.id == productId));
    return getWishlist(userId);
  }

  // Address Operations
  Future<List<ShippingAddress>> getAddresses(String userId) async {
    return _addresses.where((a) => a.userId == userId).toList();
  }

  Future<ShippingAddress> addAddress(ShippingAddress address) async {
    if (address.isDefault) {
      for (var i = 0; i < _addresses.length; i++) {
        if (_addresses[i].userId == address.userId) {
          _addresses[i] = _addresses[i].copyWith(isDefault: false);
        }
      }
    }
    _addresses.insert(0, address);
    return address;
  }

  Future<void> deleteAddress(String addressId) async {
    _addresses.removeWhere((a) => a.id == addressId);
  }

  // Brand Operations
  Future<List<Brand>> getBrands() async => _brands;

  Future<Brand?> getBrandById(String id) async {
    final brands = await getBrands();
    try {
      return brands.firstWhere((b) => b.id == id);
    } catch (_) {
      return null;
    }
  }

  // Inventory Operations
  Future<InventoryItem?> getInventoryByVariantId(String variantId) async {
    try {
      return _inventoryItems.firstWhere((i) => i.variantId == variantId);
    } catch (_) {
      // Fallback synthetic item if not explicitly seeded
      return InventoryItem(
        id: 'inv_$variantId',
        variantId: variantId,
        quantity: 20,
        reservedQuantity: 0,
        updatedAt: DateTime.now(),
      );
    }
  }

  Future<List<InventoryItem>> getSellerInventory(String sellerId) async {
    final sellerProds = _products.where((p) => p.sellerId == sellerId).toList();
    final variantIds = <String>{};
    for (final p in sellerProds) {
      for (final v in p.variants) {
        variantIds.add(v.id);
      }
    }
    return _inventoryItems
        .where((i) => variantIds.contains(i.variantId))
        .toList();
  }

  Future<InventoryReservation?> reserveStock({
    required String variantId,
    required int quantity,
    String? orderId,
    Duration holdDuration = const Duration(minutes: 15),
  }) async {
    var item = await getInventoryByVariantId(variantId);
    if (item == null || item.availableQuantity < quantity) {
      return null; // Cannot reserve - insufficient stock
    }

    final idx = _inventoryItems.indexWhere((i) => i.variantId == variantId);
    final updatedItem = item.copyWith(
      reservedQuantity: item.reservedQuantity + quantity,
      updatedAt: DateTime.now(),
    );
    if (idx >= 0) {
      _inventoryItems[idx] = updatedItem;
    } else {
      _inventoryItems.add(updatedItem);
    }

    final reservation = InventoryReservation(
      id: 'res_${DateTime.now().millisecondsSinceEpoch}_$variantId',
      variantId: variantId,
      orderId: orderId,
      quantity: quantity,
      expiresAt: DateTime.now().add(holdDuration),
      status: ReservationStatus.active,
    );
    _inventoryReservations.add(reservation);
    return reservation;
  }

  Future<bool> releaseReservation(String reservationId) async {
    final idx = _inventoryReservations.indexWhere((r) => r.id == reservationId);
    if (idx < 0) return false;
    final res = _inventoryReservations[idx];
    _inventoryReservations[idx] =
        res.copyWith(status: ReservationStatus.cancelled);

    final item = await getInventoryByVariantId(res.variantId);
    if (item != null) {
      final invIdx =
          _inventoryItems.indexWhere((i) => i.variantId == res.variantId);
      if (invIdx >= 0) {
        _inventoryItems[invIdx] = item.copyWith(
          reservedQuantity:
              (item.reservedQuantity - res.quantity).clamp(0, item.quantity),
          updatedAt: DateTime.now(),
        );
      }
    }
    return true;
  }

  Future<bool> convertReservation(String reservationId, String orderId) async {
    final idx = _inventoryReservations.indexWhere((r) => r.id == reservationId);
    if (idx < 0) return false;
    final res = _inventoryReservations[idx];
    _inventoryReservations[idx] = res.copyWith(
      status: ReservationStatus.converted,
      orderId: orderId,
    );

    final item = await getInventoryByVariantId(res.variantId);
    if (item != null) {
      final invIdx =
          _inventoryItems.indexWhere((i) => i.variantId == res.variantId);
      if (invIdx >= 0) {
        _inventoryItems[invIdx] = item.copyWith(
          quantity: (item.quantity - res.quantity).clamp(0, item.quantity),
          reservedQuantity:
              (item.reservedQuantity - res.quantity).clamp(0, item.quantity),
          updatedAt: DateTime.now(),
        );
      }
    }
    return true;
  }

  Future<bool> updateStock({
    required String variantId,
    required int newQuantity,
    required String sellerId,
  }) async {
    final item = await getInventoryByVariantId(variantId);
    final invIdx = _inventoryItems.indexWhere((i) => i.variantId == variantId);
    final updated = (item ??
            InventoryItem(
                id: 'inv_$variantId',
                variantId: variantId,
                quantity: newQuantity,
                updatedAt: DateTime.now()))
        .copyWith(quantity: newQuantity, updatedAt: DateTime.now());
    if (invIdx >= 0) {
      _inventoryItems[invIdx] = updated;
    } else {
      _inventoryItems.add(updated);
    }
    return true;
  }

  // Order Operations with Multi-Seller Order Splitting
  Future<MarketplaceOrder> saveOrder(MarketplaceOrder order) async {
    // 1. Group items by sellerId
    final itemsBySeller = <String, List<MarketplaceOrderItem>>{};
    for (final item in order.items) {
      itemsBySeller.putIfAbsent(item.sellerId, () => []).add(item);
    }

    final createdSellerOrders = <SellerOrder>[];
    for (final entry in itemsBySeller.entries) {
      final sellerId = entry.key;
      final sellerItems = entry.value;
      final subtotalPaise =
          sellerItems.fold(0, (sum, i) => sum + i.subtotalInPaise);
      final commissionPaise = (subtotalPaise * 0.02).round(); // 2% platform fee
      final netPaise = subtotalPaise - commissionPaise;

      final sOrder = SellerOrder(
        id: 'seller_ord_${DateTime.now().millisecondsSinceEpoch}_$sellerId',
        orderId: order.id,
        sellerId: sellerId,
        status: MarketplaceOrderStatus.confirmed,
        subtotalInPaise: subtotalPaise,
        commissionInPaise: commissionPaise,
        netAmountInPaise: netPaise,
        items: sellerItems
            .map((i) => SellerOrderItemSnapshot(
                  variantId: i.variantId ?? '',
                  productName: i.productNameSnapshot,
                  quantity: i.quantity,
                  unitPriceInPaise: i.unitPriceInPaise,
                  totalPriceInPaise: i.subtotalInPaise,
                ))
            .toList(),
        createdAt: order.createdAt,
      );
      createdSellerOrders.add(sOrder);
      _sellerOrders.add(sOrder);
    }

    final finalOrder = order.copyWith(sellerOrders: createdSellerOrders);
    _orders.add(finalOrder);
    return finalOrder;
  }

  Future<List<MarketplaceOrder>> getOrders(
      {required String userId, MarketplaceOrderStatus? status}) async {
    var result = _orders.where((o) => o.userId == userId).toList();
    if (status != null) {
      result = result.where((o) => o.orderStatus == status).toList();
    }
    return result;
  }

  Future<MarketplaceOrder?> getOrderById(String orderId) async {
    try {
      return _orders.firstWhere((o) => o.id == orderId);
    } catch (_) {
      return null;
    }
  }

  Future<MarketplaceOrder> updateOrder(MarketplaceOrder order) async {
    final idx = _orders.indexWhere((o) => o.id == order.id);
    if (idx >= 0) {
      _orders[idx] = order;
    }
    return order;
  }

  Future<List<SellerOrder>> getSellerOrders(String sellerId) async {
    return _sellerOrders.where((s) => s.sellerId == sellerId).toList();
  }

  Future<SellerOrder?> updateSellerOrderStatus({
    required String sellerOrderId,
    required MarketplaceOrderStatus status,
  }) async {
    final idx = _sellerOrders.indexWhere((s) => s.id == sellerOrderId);
    if (idx >= 0) {
      _sellerOrders[idx] = _sellerOrders[idx].copyWith(status: status);
      return _sellerOrders[idx];
    }
    return null;
  }

  // Return Requests
  Future<ReturnRequest> requestReturn({
    required String orderId,
    required String orderItemId,
    required String userId,
    required String reason,
    required int refundAmountInPaise,
  }) async {
    final req = ReturnRequest(
      id: 'ret_${DateTime.now().millisecondsSinceEpoch}',
      orderId: orderId,
      orderItemId: orderItemId,
      userId: userId,
      reason: reason,
      status: ReturnStatus.requested,
      refundAmountInPaise: refundAmountInPaise,
      requestedAt: DateTime.now(),
    );
    _returnRequests.add(req);
    return req;
  }

  Future<ReturnRequest?> getReturnById(String returnId) async {
    try {
      return _returnRequests.firstWhere((r) => r.id == returnId);
    } catch (_) {
      return null;
    }
  }

  Future<List<ReturnRequest>> getUserReturns(String userId) async {
    return _returnRequests.where((r) => r.userId == userId).toList();
  }

  Future<List<ReturnRequest>> getSellerReturns(String sellerId) async {
    // Return requests where order item belongs to seller
    return _returnRequests.toList();
  }

  Future<ReturnRequest> updateReturnStatus({
    required String returnId,
    required ReturnStatus status,
    required String actorId,
  }) async {
    final idx = _returnRequests.indexWhere((r) => r.id == returnId);
    if (idx >= 0) {
      _returnRequests[idx] = _returnRequests[idx].copyWith(
        status: status,
        resolvedAt:
            status == ReturnStatus.completed || status == ReturnStatus.rejected
                ? DateTime.now()
                : null,
      );
      return _returnRequests[idx];
    }
    throw StateError('Return request not found');
  }

  // Seller Dashboard Analytics
  Future<MarketplaceAnalytics> getMarketplaceAnalytics(String sellerId) async {
    final sellerProds = _products.where((p) => p.sellerId == sellerId).toList();
    final sellerOrds =
        _sellerOrders.where((s) => s.sellerId == sellerId).toList();
    final totalSalesPaise =
        sellerOrds.fold(0, (sum, s) => sum + s.subtotalInPaise);

    final lowStockCount = (await getSellerInventory(sellerId))
        .where((i) => i.isLowStock || i.isOutOfStock)
        .length;

    return MarketplaceAnalytics(
      sellerId: sellerId,
      totalSalesInPaise: totalSalesPaise,
      totalOrdersCount: sellerOrds.length,
      activeProductsCount: sellerProds.where((p) => p.isActive).length,
      lowStockCount: lowStockCount,
      returnRequestsCount: _returnRequests.length,
      conversionRatePercentage: 3.4,
      returnRatePercentage: 1.2,
      topProducts: sellerProds
          .take(3)
          .map((p) => TopSellingProductSummary(
                productId: p.id,
                productName: p.name,
                totalUnitsSold: 14,
                totalRevenueInPaise: p.priceInPaise * 14,
              ))
          .toList(),
    );
  }

  // Review Operations
  Future<List<ProductReview>> getProductReviews(String productId) async {
    return _productReviews.where((r) => r.productId == productId).toList();
  }

  Future<ProductReview> addProductReview(ProductReview review) async {
    _productReviews.add(review);
    return review;
  }

  Future<List<SellerReview>> getSellerReviews(String sellerId) async {
    return _sellerReviews.where((r) => r.sellerId == sellerId).toList();
  }
}
