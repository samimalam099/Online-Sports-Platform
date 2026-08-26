enum CouponType {
  percentage,
  fixed,
}

class Coupon {
  final String id;
  final String code;
  final CouponType type;
  final double value;
  final double minimumAmount;
  final double maximumDiscount;
  final DateTime validFrom;
  final DateTime validUntil;
  final int usageLimit;
  final String status; // active, expired, exhausted

  const Coupon({
    required this.id,
    required this.code,
    required this.type,
    required this.value,
    required this.minimumAmount,
    required this.maximumDiscount,
    required this.validFrom,
    required this.validUntil,
    this.usageLimit = 100,
    this.status = 'active',
  });

  double calculateDiscount(double subtotal) {
    if (subtotal < minimumAmount) return 0.0;
    if (type == CouponType.percentage) {
      final discount = subtotal * (value / 100.0);
      return discount > maximumDiscount ? maximumDiscount : discount;
    } else {
      return value > subtotal ? subtotal : value;
    }
  }
}
