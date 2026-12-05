import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';

class CheckoutOrderSummarySection extends StatelessWidget {
  final int subtotalInPaise;
  final int discountInPaise;
  final int deliveryFeeInPaise;
  final int taxInPaise;
  final int totalInPaise;
  final TextEditingController couponController;
  final String? appliedCoupon;
  final bool isApplyingCoupon;
  final String? couponError;
  final VoidCallback onApplyCoupon;
  final VoidCallback onRemoveCoupon;

  const CheckoutOrderSummarySection({
    super.key,
    required this.subtotalInPaise,
    required this.discountInPaise,
    required this.deliveryFeeInPaise,
    required this.taxInPaise,
    required this.totalInPaise,
    required this.couponController,
    required this.appliedCoupon,
    required this.isApplyingCoupon,
    required this.couponError,
    required this.onApplyCoupon,
    required this.onRemoveCoupon,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.receipt_long_outlined,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                context.tr('Price Details'),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Coupon Promo Code Input Box
          if (appliedCoupon == null)
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: couponController,
                    decoration: InputDecoration(
                      hintText: context.tr('Enter Promo Code'),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: isApplyingCoupon ? null : onApplyCoupon,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: isApplyingCoupon
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(context.tr('Apply')),
                ),
              ],
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primaryGreen.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.primaryGreen),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.primaryGreen,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        context.tr('Coupon "{appliedCoupon}" Applied', {
                          'appliedCoupon': appliedCoupon!,
                        }),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryGreen,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: onRemoveCoupon,
                  ),
                ],
              ),
            ),
          if (couponError != null) ...[
            const SizedBox(height: 6),
            Text(
              couponError!,
              style: const TextStyle(color: AppColors.error, fontSize: 12),
            ),
          ],
          const Divider(height: 24),

          // Detailed Costs Breakout
          _buildCostRow(
            context,
            label: context.tr('Subtotal'),
            amountPaise: subtotalInPaise,
          ),
          if (discountInPaise > 0)
            _buildCostRow(
              context,
              label: context.tr('Discount'),
              amountPaise: -discountInPaise,
              isDiscount: true,
            ),
          _buildCostRow(
            context,
            label: context.tr('Delivery Fee'),
            amountPaise: deliveryFeeInPaise,
            isFree: deliveryFeeInPaise == 0,
          ),
          _buildCostRow(
            context,
            label: context.tr('Tax / GST (18%)'),
            amountPaise: taxInPaise,
          ),
          const Divider(height: 20),
          _buildCostRow(
            context,
            label: context.tr('Total Amount'),
            amountPaise: totalInPaise,
            isTotal: true,
          ),
        ],
      ),
    );
  }

  Widget _buildCostRow(
    BuildContext context, {
    required String label,
    required int amountPaise,
    bool isDiscount = false,
    bool isFree = false,
    bool isTotal = false,
  }) {
    final amountRupees = (amountPaise.abs() / 100).toStringAsFixed(2);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isTotal ? 15 : 13,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: isTotal ? null : Colors.grey,
            ),
          ),
          if (isFree)
            Text(
              context.tr('FREE'),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.primaryGreen,
                fontSize: 13,
              ),
            )
          else
            Text(
              '${isDiscount ? "- " : ""}₹$amountRupees',
              style: TextStyle(
                fontSize: isTotal ? 16 : 13,
                fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
                color: isDiscount
                    ? AppColors.primaryGreen
                    : (isTotal ? AppColors.primary : null),
              ),
            ),
        ],
      ),
    );
  }
}
