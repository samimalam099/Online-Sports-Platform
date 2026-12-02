import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/router/app_routes.dart';
import '../../app/theme/app_colors.dart';
import '../../features/payments/presentation/providers/payment_providers.dart';
import '../localization/app_localizations.dart';
import '../localization/language_selector_modal.dart';
import '../localization/locale_provider.dart';

class LocationHeader extends StatelessWidget {
  final String userName;
  final String userAvatar;
  final String locationName;
  final int unreadNotificationCount;
  final VoidCallback? onLocationTap;

  const LocationHeader({
    super.key,
    this.userName = 'Player',
    this.userAvatar = '👤',
    this.locationName = 'Jaipur, Rajasthan',
    this.unreadNotificationCount = 0,
    this.onLocationTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // PLAYXERA Brand Logo (Direct display without circle or text)
        GestureDetector(
          onTap: () => context.push(AppRoutes.player),
          child: Image.asset(
            'assets/images/playxera_logo.png',
            height: 36,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Text(
              'PLAYXERA',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ),
        ),

        const Spacer(),

        // Wallet Pill Button (Beside Notifications)
        Consumer(
          builder: (context, ref, _) {
            final walletAsync = ref.watch(userWalletProvider);
            final balanceStr = walletAsync.when(
              data: (w) {
                final b = w.balance;
                return '₹${b % 1 == 0 ? b.toInt().toString() : b.toStringAsFixed(2)}';
              },
              loading: () => '...',
              error: (_, __) => '₹0',
            );

            return InkWell(
              onTap: () => context.push(AppRoutes.wallet),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen.withAlpha(20),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.primaryGreen.withAlpha(60)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.account_balance_wallet_rounded,
                      size: 16,
                      color: AppColors.primaryGreen,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      balanceStr,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryGreen,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),

        const SizedBox(width: 6),

        // Language Selector Pill Button
        Consumer(
          builder: (context, ref, _) {
            final currentLang = ref.watch(currentLanguageProvider);
            return InkWell(
              onTap: () => showLanguageSelectorModal(context, ref),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(18),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.primary.withAlpha(50)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(currentLang.flag, style: const TextStyle(fontSize: 13)),
                    const SizedBox(width: 4),
                    Text(
                      currentLang.code.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),

        const SizedBox(width: 4),

        // Notification Icon with Badge
        Stack(
          children: [
            IconButton(
              onPressed: () => context.push(AppRoutes.notifications),
              icon: const Icon(Icons.notifications_outlined, size: 24),
              tooltip: context.tr('Notifications'),
            ),
            if (unreadNotificationCount > 0)
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: AppColors.error,
                    shape: BoxShape.circle,
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 16,
                    minHeight: 16,
                  ),
                  child: Text(
                    '$unreadNotificationCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
