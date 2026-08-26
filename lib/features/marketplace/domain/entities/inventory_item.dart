class InventoryItem {
  final String id;
  final String variantId;
  final int quantity;
  final int reservedQuantity;
  final int lowStockThreshold;
  final DateTime updatedAt;

  const InventoryItem({
    required this.id,
    required this.variantId,
    required this.quantity,
    this.reservedQuantity = 0,
    this.lowStockThreshold = 5,
    required this.updatedAt,
  });

  int get availableQuantity => (quantity - reservedQuantity).clamp(0, quantity);

  bool get isLowStock =>
      availableQuantity <= lowStockThreshold && availableQuantity > 0;
  bool get isOutOfStock => availableQuantity <= 0;

  InventoryItem copyWith({
    String? id,
    String? variantId,
    int? quantity,
    int? reservedQuantity,
    int? lowStockThreshold,
    DateTime? updatedAt,
  }) {
    return InventoryItem(
      id: id ?? this.id,
      variantId: variantId ?? this.variantId,
      quantity: quantity ?? this.quantity,
      reservedQuantity: reservedQuantity ?? this.reservedQuantity,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'variantId': variantId,
      'quantity': quantity,
      'reservedQuantity': reservedQuantity,
      'availableQuantity': availableQuantity,
      'lowStockThreshold': lowStockThreshold,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory InventoryItem.fromJson(Map<String, dynamic> json) {
    return InventoryItem(
      id: json['id'] as String,
      variantId: json['variantId'] as String,
      quantity: json['quantity'] as int,
      reservedQuantity: json['reservedQuantity'] as int? ?? 0,
      lowStockThreshold: json['lowStockThreshold'] as int? ?? 5,
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }
}
