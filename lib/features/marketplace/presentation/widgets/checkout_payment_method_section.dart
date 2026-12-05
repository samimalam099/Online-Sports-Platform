import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';

class CheckoutPaymentMethodSection extends StatelessWidget {
  final String selectedMethod;
  final double walletBalance;
  final ValueChanged<String> onMethodChanged;

  const CheckoutPaymentMethodSection({
    super.key,
    required this.selectedMethod,
    required this.walletBalance,
    required this.onMethodChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final methods = [
      {
        'key': 'WALLET',
        'title': context.tr('Playxera Wallet'),
        'subtitle': context.tr('Balance: ₹{balance}', {
          'balance': walletBalance.toStringAsFixed(2),
        }),
        'icon': Icons.account_balance_wallet_outlined,
      },
      {
        'key': 'RAZORPAY',
        'title': context.tr('UPI / Cards / Netbanking'),
        'subtitle': context.tr('Pay securely via Razorpay Checkout'),
        'icon': Icons.payment_outlined,
      },
      {
        'key': 'COD',
        'title': context.tr('Cash on Delivery'),
        'subtitle': context.tr('Pay with cash when order arrives'),
        'icon': Icons.local_atm_outlined,
      },
    ];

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
                Icons.account_balance_wallet_outlined,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                context.tr('Payment Method'),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Column(
            children: methods.map((m) {
              final key = m['key'] as String;
              final title = m['title'] as String;
              final subtitle = m['subtitle'] as String;
              final icon = m['icon'] as IconData;
              final isSelected = selectedMethod == key;

              return Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: InkWell(
                  onTap: () => onMethodChanged(key),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary.withValues(alpha: 0.08)
                          : (isDark
                              ? AppColors.darkSurfaceVariant
                              : AppColors.lightSurfaceVariant),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primary
                            : Colors.transparent,
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          icon,
                          color: isSelected ? AppColors.primary : Colors.grey,
                          size: 22,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: isSelected ? AppColors.primary : null,
                                ),
                              ),
                              Text(
                                subtitle,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Radio<String>(
                          value: key,
                          groupValue: selectedMethod,
                          activeColor: AppColors.primary,
                          onChanged: (val) {
                            if (val != null) onMethodChanged(val);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
