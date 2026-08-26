import '../entities/cart_item.dart';

class CartValidationResult {
  final bool isValid;
  final List<CartItem> updatedItems;
  final List<String> changeMessages;

  const CartValidationResult({
    required this.isValid,
    required this.updatedItems,
    required this.changeMessages,
  });
}

abstract class CartRepository {
  Future<List<CartItem>> getCart(String userId);
  Future<List<CartItem>> addToCart({
    required String userId,
    required String productId,
    String? variantId,
    required int quantity,
  });
  Future<List<CartItem>> updateQuantity({
    required String userId,
    required String cartItemId,
    required int quantity,
  });
  Future<List<CartItem>> removeFromCart({
    required String userId,
    required String cartItemId,
  });
  Future<void> clearCart(String userId);
  Future<CartValidationResult> validateCart(String userId);
}
