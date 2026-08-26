import 'marketplace_enums.dart';

class ProductDiscount {
  final String id;
  final String productId;
  final String? variantId;
  final DiscountType type;
  final double value;
  final DateTime startDate;
  final DateTime endDate;
  final bool isActive;

  const ProductDiscount({
    required this.id,
    required this.productId,
    this.variantId,
    required this.type,
    required this.value,
    required this.startDate,
    required this.endDate,
    this.isActive = true,
  });

  bool get isCurrentlyValid {
    final now = DateTime.now();
    return isActive && now.isAfter(startDate) && now.isBefore(endDate);
  }

  int calculateDiscountInPaise(int basePriceInPaise) {
    if (!isCurrentlyValid) return 0;
    if (type == DiscountType.percentage) {
      return ((basePriceInPaise * value) / 100).round();
    } else {
      // Fixed amount in rupees converted to paise
      final discountPaise = (value * 100).round();
      return discountPaise.clamp(0, basePriceInPaise);
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productId': productId,
      if (variantId != null) 'variantId': variantId,
      'type': type.name,
      'value': value,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'isActive': isActive,
    };
  }

  factory ProductDiscount.fromJson(Map<String, dynamic> json) {
    return ProductDiscount(
      id: json['id'] as String,
      productId: json['productId'] as String,
      variantId: json['variantId'] as String?,
      type: DiscountType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => DiscountType.percentage,
      ),
      value: (json['value'] as num).toDouble(),
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: DateTime.parse(json['endDate'] as String),
      isActive: json['isActive'] as bool? ?? true,
    );
  }
}
