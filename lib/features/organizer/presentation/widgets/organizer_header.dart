import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../payments/presentation/providers/payment_providers.dart';
import '../../domain/entities/organizer_dashboard_data.dart';
import '../../domain/entities/organizer_profile.dart';
import 'notification_dropdown.dart';
import 'profile_dropdown.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/localization/language_selector_modal.dart';
import '../../../../core/localization/locale_provider.dart';

class OrganizerHeader extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final OrganizerProfile? organizer;
  final List<OrganizerNotificationItem> notifications;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onSelectMenuOption;
  final VoidCallback onClearNotifications;
  final bool isSubTab;
  final VoidCallback? onBackPressed;

  const OrganizerHeader({
    super.key,
    required this.title,
    required this.organizer,
    required this.notifications,
    required this.onSearchChanged,
    required this.onSelectMenuOption,
    required this.onClearNotifications,
    this.isSubTab = false,
    this.onBackPressed,
  });

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final isWide = screenWidth >= 960;
    final hasDrawer = Scaffold.maybeOf(context)?.hasDrawer ?? false;

    return AppBar(
      leading: isSubTab && onBackPressed != null
          ? IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              tooltip: context.tr('Back to Organizer Dashboard'),
              onPressed: onBackPressed,
            )
          : (hasDrawer
              ? IconButton(
                  icon: const Icon(Icons.menu_rounded),
                  tooltip: context.tr('Open Menu'),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                )
              : null),
      titleSpacing: (isSubTab || hasDrawer) ? 4 : 16,
      title: Text(
        screenWidth < 600 && title == 'Organizer Dashboard'
            ? context.tr('organizer_hub')
            : context.tr(title),
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: screenWidth < 600 ? 17 : 19,
          fontWeight: FontWeight.bold,
          color: isDark ? Colors.white : AppColors.primary,
        ),
      ),
      actions: [
        // Search Box (Desktop Only)
        if (isWide)
          Container(
            width: 180,
            height: 36,
            margin: const EdgeInsets.only(right: 8),
            child: TextField(
              onChanged: onSearchChanged,
              decoration: InputDecoration(
                hintText: context.tr('Search events...'),
                hintStyle: const TextStyle(fontSize: 11),
                prefixIcon: const Icon(Icons.search_rounded, size: 16),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                fillColor: isDark
                    ? AppColors.darkSurfaceVariant
                    : const Color(0xFFF1F5F9),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

        // Live Wallet Pill (Connected to Backend)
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
                margin: const EdgeInsets.only(right: 6),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen.withAlpha(25),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.primaryGreen.withAlpha(70)),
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

        NotificationDropdown(
          notifications: notifications,
          onClearAll: onClearNotifications,
        ),
        const SizedBox(width: 4),

        // Language Selector Pill Button (Compact on mobile, full pill on tablets/desktops)
        Consumer(
          builder: (context, ref, _) {
            final currentLang = ref.watch(currentLanguageProvider);
            return InkWell(
              onTap: () => showLanguageSelectorModal(context, ref),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                margin: const EdgeInsets.only(right: 6),
                padding: EdgeInsets.symmetric(
                    horizontal: screenWidth < 600 ? 6 : 8, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(20),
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

        ProfileDropdown(
          organizer: organizer,
          onSelectOption: onSelectMenuOption,
        ),
        const SizedBox(width: 8),
      ],
    );
  }
}
