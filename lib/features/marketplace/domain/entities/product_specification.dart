class ProductSpecification {
  final String productId;
  final String key;
  final String value;
  final String? unit;

  const ProductSpecification({
    required this.productId,
    required this.key,
    required this.value,
    this.unit,
  });

  String get formattedValue =>
      unit != null && unit!.isNotEmpty ? '$value $unit' : value;

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'key': key,
      'value': value,
      if (unit != null) 'unit': unit,
    };
  }

  factory ProductSpecification.fromJson(Map<String, dynamic> json) {
    return ProductSpecification(
      productId: json['productId'] as String? ?? '',
      key: json['key'] as String,
      value: json['value'] as String,
      unit: json['unit'] as String?,
    );
  }
}
