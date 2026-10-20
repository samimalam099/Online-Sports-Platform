import '../../domain/entities/cart_item.dart';
import '../../domain/entities/marketplace_enums.dart';
import '../../domain/repositories/cart_repository.dart';
import '../datasources/marketplace_local_data_source.dart';

class CartRepositoryImpl implements CartRepository {
  final MarketplaceLocalDataSource _dataSource;

  CartRepositoryImpl(this._dataSource);

  @override
  Future<List<CartItem>> getCart(String userId) {
    return _dataSource.getCart(userId);
  }

  @override
  Future<List<CartItem>> addToCart({
    required String userId,
    required String productId,
    String? variantId,
    required int quantity,
  }) {
    return _dataSource.addToCart(
      userId: userId,
      productId: productId,
      variantId: variantId,
      quantity: quantity,
    );
  }

  @override
  Future<List<CartItem>> updateQuantity({
    required String userId,
    required String cartItemId,
    required int quantity,
  }) {
    return _dataSource.updateCartQuantity(
      userId: userId,
      cartItemId: cartItemId,
      quantity: quantity,
    );
  }

  @override
  Future<List<CartItem>> removeFromCart({
    required String userId,
    required String cartItemId,
  }) {
    return _dataSource.removeFromCart(
      userId: userId,
      cartItemId: cartItemId,
    );
  }

  @override
  Future<void> clearCart(String userId) {
    return _dataSource.clearCart(userId);
  }

  @override
  Future<CartValidationResult> validateCart(String userId) async {
    final currentItems = await _dataSource.getCart(userId);
    final messages = <String>[];
    var isValid = true;
    final updatedList = <CartItem>[];

    for (final item in currentItems) {
      final product = await _dataSource.getProductById(item.productId);
      if (product == null || !product.isActive) {
        isValid = false;
        messages.add(
            'Product ${item.productSnapshot.name} is no longer available and was removed.');
        await _dataSource.removeFromCart(userId: userId, cartItemId: item.id);
        continue;
      }

      var currentPrice = product.priceInPaise;
      var availableStock = 99;

      if (item.variantId != null && product.variants.isNotEmpty) {
        final variant = product.variants.firstWhere(
          (v) => v.id == item.variantId,
          orElse: () => product.variants.first,
        );
        currentPrice = variant.priceInPaise;
        availableStock = variant.stockQuantity;
        if (!variant.isAvailable) {
          isValid = false;
          messages.add(
              'Variant ${variant.name} for ${product.name} is out of stock.');
          await _dataSource.removeFromCart(userId: userId, cartItemId: item.id);
          continue;
        }
      } else {
        if (product.stockStatus == StockStatus.outOfStock) {
          isValid = false;
          messages.add('${product.name} is out of stock.');
          await _dataSource.removeFromCart(userId: userId, cartItemId: item.id);
          continue;
        }
      }

      if (item.unitPriceInPaise != currentPrice) {
        isValid = false;
        messages.add(
            'Price for ${product.name} changed from ₹${item.unitPriceInRupees} to ₹${currentPrice / 100.0}.');
      }

      var finalQty = item.quantity;
      if (finalQty > availableStock) {
        isValid = false;
        finalQty = availableStock;
        messages.add(
            'Quantity for ${product.name} adjusted to available stock ($availableStock).');
      }

      final updatedItem = item.copyWith(
        unitPriceInPaise: currentPrice,
        quantity: finalQty,
        productSnapshot: product,
      );
      updatedList.add(updatedItem);
    }

    return CartValidationResult(
      isValid: isValid,
      updatedItems: updatedList,
      changeMessages: messages,
    );
  }
}
