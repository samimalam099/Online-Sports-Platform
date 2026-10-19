import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../data/datasources/marketplace_local_data_source.dart';
import '../../data/datasources/marketplace_remote_data_source.dart';
import '../../data/repositories/brand_repository_impl.dart';
import '../../data/repositories/cart_repository_impl.dart';
import '../../data/repositories/category_repository_impl.dart';
import '../../data/repositories/inventory_repository_impl.dart';
import '../../data/repositories/marketplace_order_repository_impl.dart';
import '../../data/repositories/product_repository_impl.dart';
import '../../data/repositories/product_review_repository_impl.dart';
import '../../data/repositories/return_repository_impl.dart';
import '../../data/repositories/seller_repository_impl.dart';
import '../../data/repositories/wishlist_repository_impl.dart';
import '../../data/services/mock_shipping_service.dart';
import '../../domain/entities/brand.dart';
import '../../domain/entities/cart_item.dart';
import '../../domain/entities/inventory_item.dart';
import '../../domain/entities/marketplace_analytics.dart';
import '../../domain/entities/marketplace_category.dart';
import '../../domain/entities/marketplace_enums.dart';
import '../../domain/entities/marketplace_order.dart';
import '../../domain/entities/marketplace_seller.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/product_comparison.dart';
import '../../domain/entities/product_filter.dart';
import '../../domain/entities/product_review.dart';
import '../../domain/entities/return_request.dart';
import '../../domain/entities/seller_order.dart';
import '../../domain/entities/shipping_address.dart';
import '../../domain/entities/wishlist_item.dart';
import '../../domain/repositories/brand_repository.dart';
import '../../domain/repositories/cart_repository.dart';
import '../../domain/repositories/category_repository.dart';
import '../../domain/repositories/inventory_repository.dart';
import '../../domain/repositories/marketplace_order_repository.dart';
import '../../domain/repositories/product_repository.dart';
import '../../domain/repositories/product_review_repository.dart';
import '../../domain/repositories/return_repository.dart';
import '../../domain/repositories/seller_repository.dart';
import '../../domain/repositories/wishlist_repository.dart';
import '../../domain/services/product_comparison_service.dart';
import '../../domain/services/shipping_service.dart';

// Infrastructure Providers
final marketplaceLocalDataSourceProvider =
    Provider<MarketplaceLocalDataSource>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return MarketplaceRemoteDataSourceImpl(apiClient);
});

final marketplaceRemoteDataSourceProvider =
    Provider<MarketplaceRemoteDataSource>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return MarketplaceRemoteDataSourceImpl(apiClient);
});

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  final localDs = ref.watch(marketplaceLocalDataSourceProvider);
  final remoteDs = ref.watch(marketplaceRemoteDataSourceProvider);
  return ProductRepositoryImpl(localDs, remoteDs);
});

final brandRepositoryProvider = Provider<BrandRepository>((ref) {
  final ds = ref.watch(marketplaceLocalDataSourceProvider);
  return BrandRepositoryImpl(ds);
});

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  final ds = ref.watch(marketplaceLocalDataSourceProvider);
  return CategoryRepositoryImpl(ds);
});

final inventoryRepositoryProvider = Provider<InventoryRepository>((ref) {
  final ds = ref.watch(marketplaceLocalDataSourceProvider);
  return InventoryRepositoryImpl(ds);
});

final shippingServiceProvider = Provider<ShippingService>((ref) {
  return MockShippingService();
});

final returnRepositoryProvider = Provider<ReturnRepository>((ref) {
  final ds = ref.watch(marketplaceLocalDataSourceProvider);
  return ReturnRepositoryImpl(ds);
});

final productComparisonServiceProvider =
    Provider<ProductComparisonService>((ref) {
  return ProductComparisonService();
});

final sellerRepositoryProvider = Provider<SellerRepository>((ref) {
  final ds = ref.watch(marketplaceLocalDataSourceProvider);
  return SellerRepositoryImpl(ds);
});

final cartRepositoryProvider = Provider<CartRepository>((ref) {
  final ds = ref.watch(marketplaceLocalDataSourceProvider);
  return CartRepositoryImpl(ds);
});

final wishlistRepositoryProvider = Provider<WishlistRepository>((ref) {
  final ds = ref.watch(marketplaceLocalDataSourceProvider);
  return WishlistRepositoryImpl(ds);
});

final marketplaceOrderRepositoryProvider =
    Provider<MarketplaceOrderRepository>((ref) {
  final ds = ref.watch(marketplaceLocalDataSourceProvider);
  return MarketplaceOrderRepositoryImpl(ds);
});

final productReviewRepositoryProvider =
    Provider<ProductReviewRepository>((ref) {
  final ds = ref.watch(marketplaceLocalDataSourceProvider);
  return ProductReviewRepositoryImpl(ds);
});

// Brand List
final marketplaceBrandsProvider = FutureProvider<List<Brand>>((ref) async {
  final repo = ref.watch(brandRepositoryProvider);
  return repo.getBrands();
});

// Product Comparison State
final comparisonProductIdsProvider = StateProvider<List<String>>((ref) => []);

final productComparisonProvider =
    FutureProvider<ProductComparison?>((ref) async {
  final ids = ref.watch(comparisonProductIdsProvider);
  if (ids.length < 2) return null;

  final productRepo = ref.watch(productRepositoryProvider);
  final comparisonService = ref.watch(productComparisonServiceProvider);

  final products = <Product>[];
  for (final id in ids) {
    final p = await productRepo.getProductById(id);
    if (p != null) products.add(p);
  }

  if (products.length < 2) return null;
  return comparisonService.compareProducts(products);
});

// Seller Dashboard Analytics
final sellerDashboardAnalyticsProvider =
    FutureProvider.family<MarketplaceAnalytics, String>((ref, sellerId) async {
  final ds = ref.watch(marketplaceLocalDataSourceProvider);
  return ds.getMarketplaceAnalytics(sellerId);
});

final sellerOrdersProvider =
    FutureProvider.family<List<SellerOrder>, String>((ref, sellerId) async {
  final ds = ref.watch(marketplaceLocalDataSourceProvider);
  return ds.getSellerOrders(sellerId);
});

final sellerInventoryProvider =
    FutureProvider.family<List<InventoryItem>, String>((ref, sellerId) async {
  final repo = ref.watch(inventoryRepositoryProvider);
  return repo.getSellerInventory(sellerId);
});

// User Returns Provider
final userReturnsProvider =
    FutureProvider.family<List<ReturnRequest>, String>((ref, userId) async {
  final repo = ref.watch(returnRepositoryProvider);
  return repo.getUserReturns(userId);
});

// Category List
final marketplaceCategoriesProvider =
    FutureProvider<List<MarketplaceCategory>>((ref) async {
  final repo = ref.watch(categoryRepositoryProvider);
  return repo.getCategories();
});

// Search & Filter State
final productSearchQueryProvider = StateProvider<String>((ref) => '');

final productFilterProvider =
    StateProvider<ProductFilter>((ref) => const ProductFilter());

final productSortOptionProvider =
    StateProvider<ProductSortOption>((ref) => ProductSortOption.recommended);

// Filtered Product List Provider
final productListProvider = FutureProvider<List<Product>>((ref) async {
  final repo = ref.watch(productRepositoryProvider);
  final filter = ref.watch(productFilterProvider);
  final query = ref.watch(productSearchQueryProvider);
  final sort = ref.watch(productSortOptionProvider);

  final activeFilter = filter.copyWith(
    searchQuery: query.isNotEmpty ? query : filter.searchQuery,
    sortOption: sort,
  );

  return repo.getProducts(filter: activeFilter);
});

// Sectioned Products
final featuredProductsProvider = FutureProvider<List<Product>>((ref) async {
  final repo = ref.watch(productRepositoryProvider);
  final filter = ref.watch(productFilterProvider);
  return repo.getFeaturedProducts(
    filter: filter.sportId != null ? ProductFilter(sportId: filter.sportId) : null,
  );
});

final popularProductsProvider = FutureProvider<List<Product>>((ref) async {
  final repo = ref.watch(productRepositoryProvider);
  final filter = ref.watch(productFilterProvider);
  return repo.getPopularProducts(
    filter: filter.sportId != null ? ProductFilter(sportId: filter.sportId) : null,
  );
});

final newArrivalsProvider = FutureProvider<List<Product>>((ref) async {
  final repo = ref.watch(productRepositoryProvider);
  final filter = ref.watch(productFilterProvider);
  return repo.getNewArrivals(
    filter: filter.sportId != null ? ProductFilter(sportId: filter.sportId) : null,
  );
});

final discountOffersProvider = FutureProvider<List<Product>>((ref) async {
  final repo = ref.watch(productRepositoryProvider);
  final filter = ref.watch(productFilterProvider);
  return repo.getDiscountedOffers(
    filter: filter.sportId != null ? ProductFilter(sportId: filter.sportId) : null,
  );
});

// Product Details Provider
final productDetailsProvider =
    FutureProvider.family<Product?, String>((ref, id) async {
  final repo = ref.watch(productRepositoryProvider);
  return repo.getProductById(id);
});

// Seller Details Provider
final sellerProvider =
    FutureProvider.family<MarketplaceSeller?, String>((ref, id) async {
  final repo = ref.watch(sellerRepositoryProvider);
  return repo.getSellerById(id);
});

// Cart Notifier & State
class CartNotifier extends StateNotifier<AsyncValue<List<CartItem>>> {
  final CartRepository _repository;
  final String _userId = 'current_user';

  CartNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadCart();
  }

  Future<void> loadCart() async {
    try {
      state = const AsyncValue.loading();
      final items = await _repository.getCart(_userId);
      state = AsyncValue.data(items);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addToCart({
    required String productId,
    String? variantId,
    required int quantity,
  }) async {
    try {
      final updated = await _repository.addToCart(
        userId: _userId,
        productId: productId,
        variantId: variantId,
        quantity: quantity,
      );
      state = AsyncValue.data(updated);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateQuantity(String cartItemId, int quantity) async {
    try {
      final updated = await _repository.updateQuantity(
        userId: _userId,
        cartItemId: cartItemId,
        quantity: quantity,
      );
      state = AsyncValue.data(updated);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> removeFromCart(String cartItemId) async {
    try {
      final updated = await _repository.removeFromCart(
        userId: _userId,
        cartItemId: cartItemId,
      );
      state = AsyncValue.data(updated);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<CartValidationResult> validateCart() async {
    final result = await _repository.validateCart(_userId);
    state = AsyncValue.data(result.updatedItems);
    return result;
  }

  Future<void> clearCart() async {
    await _repository.clearCart(_userId);
    state = const AsyncValue.data([]);
  }
}

final cartNotifierProvider =
    StateNotifierProvider<CartNotifier, AsyncValue<List<CartItem>>>((ref) {
  final repo = ref.watch(cartRepositoryProvider);
  return CartNotifier(repo);
});

// Wishlist Notifier & State
class WishlistNotifier extends StateNotifier<AsyncValue<List<WishlistItem>>> {
  final WishlistRepository _repository;
  final String _userId = 'current_user';

  WishlistNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadWishlist();
  }

  Future<void> loadWishlist() async {
    try {
      state = const AsyncValue.loading();
      final items = await _repository.getWishlist(_userId);
      state = AsyncValue.data(items);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> toggleWishlist(String productId) async {
    try {
      final isFav =
          await _repository.isInWishlist(userId: _userId, productId: productId);
      List<WishlistItem> updated;
      if (isFav) {
        updated = await _repository.removeFromWishlist(
            userId: _userId, productId: productId);
      } else {
        updated = await _repository.addToWishlist(
            userId: _userId, productId: productId);
      }
      state = AsyncValue.data(updated);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final wishlistNotifierProvider =
    StateNotifierProvider<WishlistNotifier, AsyncValue<List<WishlistItem>>>(
        (ref) {
  final repo = ref.watch(wishlistRepositoryProvider);
  return WishlistNotifier(repo);
});

// Checkout State & Notifier
class CheckoutState {
  final ShippingAddress? selectedAddress;
  final String paymentMethod;
  final bool isProcessing;
  final String? error;
  final MarketplaceOrder? createdOrder;

  const CheckoutState({
    this.selectedAddress,
    this.paymentMethod = 'UPI',
    this.isProcessing = false,
    this.error,
    this.createdOrder,
  });

  CheckoutState copyWith({
    ShippingAddress? selectedAddress,
    String? paymentMethod,
    bool? isProcessing,
    String? error,
    MarketplaceOrder? createdOrder,
  }) {
    return CheckoutState(
      selectedAddress: selectedAddress ?? this.selectedAddress,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      isProcessing: isProcessing ?? this.isProcessing,
      error: error,
      createdOrder: createdOrder ?? this.createdOrder,
    );
  }
}

class CheckoutNotifier extends StateNotifier<CheckoutState> {
  final MarketplaceOrderRepository _orderRepo;
  final CartRepository _cartRepo;
  final String _userId = 'current_user';

  CheckoutNotifier(this._orderRepo, this._cartRepo)
      : super(CheckoutState(
          selectedAddress: const ShippingAddress(
            id: 'addr_default',
            userId: 'current_user',
            name: 'John Player',
            phone: '+91 9876543210',
            addressLine1: 'Flat 402, Highrise Sports Enclave',
            addressLine2: 'Outer Ring Road, Indiranagar',
            city: 'Bengaluru',
            state: 'Karnataka',
            postalCode: '560038',
            country: 'India',
            isDefault: true,
          ),
        ));

  void selectAddress(ShippingAddress address) {
    state = state.copyWith(selectedAddress: address);
  }

  void selectPaymentMethod(String method) {
    state = state.copyWith(paymentMethod: method);
  }

  Future<MarketplaceOrder?> placeOrderAndPay() async {
    if (state.selectedAddress == null) {
      state = state.copyWith(error: 'Please select a shipping address.');
      return null;
    }

    try {
      state = state.copyWith(isProcessing: true, error: null);

      // Validate cart first
      final valResult = await _cartRepo.validateCart(_userId);
      if (!valResult.isValid) {
        state = state.copyWith(
          isProcessing: false,
          error: valResult.changeMessages.join(' '),
        );
        return null;
      }

      final items = await _cartRepo.getCart(_userId);
      if (items.isEmpty) {
        state = state.copyWith(
          isProcessing: false,
          error: 'Your cart is empty.',
        );
        return null;
      }

      // Step 1: Create Order via real backend or repo
      final order = await _orderRepo.createOrder(
        userId: _userId,
        items: items,
        shippingAddress: state.selectedAddress!,
        paymentMethod: state.paymentMethod,
      );

      MarketplaceOrder finalOrder = order;
      if (order.orderStatus == MarketplaceOrderStatus.pending &&
          state.paymentMethod.toUpperCase() != 'COD') {
        finalOrder = await _orderRepo.verifyPaymentAndConfirmOrder(
          orderId: order.id,
          paymentId: 'pay_tx_${DateTime.now().millisecondsSinceEpoch}',
        );
      }

      state = state.copyWith(isProcessing: false, createdOrder: finalOrder);
      return finalOrder;
    } catch (e) {
      state = state.copyWith(isProcessing: false, error: e.toString());
      return null;
    }
  }
}

final checkoutNotifierProvider =
    StateNotifierProvider<CheckoutNotifier, CheckoutState>((ref) {
  final orderRepo = ref.watch(marketplaceOrderRepositoryProvider);
  final cartRepo = ref.watch(cartRepositoryProvider);
  return CheckoutNotifier(orderRepo, cartRepo);
});

// Orders History Provider
final marketplaceOrdersProvider =
    FutureProvider.family<List<MarketplaceOrder>, MarketplaceOrderStatus?>(
        (ref, status) async {
  final repo = ref.watch(marketplaceOrderRepositoryProvider);
  return repo.getOrders(userId: 'current_user', status: status);
});

// Order Detail Provider
final orderDetailProvider =
    FutureProvider.family<MarketplaceOrder?, String>((ref, orderId) async {
  final repo = ref.watch(marketplaceOrderRepositoryProvider);
  return repo.getOrderById(orderId);
});

// Product Reviews Provider
final productReviewsProvider =
    FutureProvider.family<List<ProductReview>, String>((ref, productId) async {
  final repo = ref.watch(productReviewRepositoryProvider);
  return repo.getProductReviews(productId);
});
