import 'product.dart';
import 'product_variant.dart';

class CartItem {
  final String id;
  final String cartId;
  final String productId;
  final String? variantId;
  final String sellerId;
  final int quantity;
  final int unitPriceInPaise;
  final Product productSnapshot;
  final ProductVariant? variantSnapshot;

  const CartItem({
    required this.id,
    required this.cartId,
    required this.productId,
    this.variantId,
    required this.sellerId,
    required this.quantity,
    required this.unitPriceInPaise,
    required this.productSnapshot,
    this.variantSnapshot,
  });

  int get subtotalInPaise => unitPriceInPaise * quantity;
  double get unitPriceInRupees => unitPriceInPaise / 100.0;
  double get subtotalInRupees => subtotalInPaise / 100.0;

  CartItem copyWith({
    String? id,
    String? cartId,
    String? productId,
    String? variantId,
    String? sellerId,
    int? quantity,
    int? unitPriceInPaise,
    Product? productSnapshot,
    ProductVariant? variantSnapshot,
  }) {
    return CartItem(
      id: id ?? this.id,
      cartId: cartId ?? this.cartId,
      productId: productId ?? this.productId,
      variantId: variantId ?? this.variantId,
      sellerId: sellerId ?? this.sellerId,
      quantity: quantity ?? this.quantity,
      unitPriceInPaise: unitPriceInPaise ?? this.unitPriceInPaise,
      productSnapshot: productSnapshot ?? this.productSnapshot,
      variantSnapshot: variantSnapshot ?? this.variantSnapshot,
    );
  }
}
