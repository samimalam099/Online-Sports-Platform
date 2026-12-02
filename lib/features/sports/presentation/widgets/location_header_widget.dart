import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../providers/location_provider.dart';
import 'package:sports_platform/features/sports/presentation/widgets/location_selector_sheet.dart';

import '../../../../core/localization/app_localizations.dart';
class LocationHeaderWidget extends ConsumerWidget {
  const LocationHeaderWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locationAsync = ref.watch(locationProvider);
    final user = ref.watch(currentUserProvider);
    final theme = Theme.of(context);

    final locationText = locationAsync.when(
      data: (loc) => loc.displayName,
      loading: () => 'Locating...',
      error: (_, __) => 'Jaipur, Rajasthan',
    );

    return Row(
      children: [
        // Location selector pill
        Expanded(
          child: InkWell(
            onTap: () => LocationSelectorSheet.show(context),
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.location_on_rounded,
                    color: AppColors.primary,
                    size: 24,
                  ),
                  AppSpacing.gapXs,
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          context.tr('Location'),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: AppColors.darkTextMuted,
                          ),
                        ),
                        Text(
                          locationText,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
        ),

        // Wallet Button
        IconButton(
          icon: const Icon(Icons.account_balance_wallet_outlined, size: 24),
          tooltip: context.tr('Wallet'),
          onPressed: () => context.push(AppRoutes.wallet),
        ),

        // Notification Bell Icon with Badge
        IconButton(
          icon: Stack(
            children: [
              const Icon(Icons.notifications_outlined, size: 26),
              Positioned(
                right: 2,
                top: 2,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
          onPressed: () => context.push(AppRoutes.notifications),
        ),

        AppSpacing.gapXs,

        // User Avatar Button
        InkWell(
          onTap: () => context.push(AppRoutes.player),
          customBorder: const CircleBorder(),
          child: CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.primary.withAlpha(40),
            child: Text(
              user?.name.isNotEmpty == true ? user!.name[0].toUpperCase() : 'S',
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
