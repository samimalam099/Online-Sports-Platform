import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../app/router/app_routes.dart';
import '../../app/theme/app_colors.dart';

class LocationHeader extends StatelessWidget {
  final String userName;
  final String userAvatar;
  final String locationName;
  final int unreadNotificationCount;
  final VoidCallback? onLocationTap;

  const LocationHeader({
    super.key,
    this.userName = 'Samim',
    this.userAvatar = '👤',
    this.locationName = 'Jaipur, Rajasthan',
    this.unreadNotificationCount = 2,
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

        // Notification Icon with Badge
        Stack(
          children: [
            IconButton(
              onPressed: () => context.push(AppRoutes.notifications),
              icon: const Icon(Icons.notifications_outlined, size: 24),
              tooltip: 'Notifications',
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
