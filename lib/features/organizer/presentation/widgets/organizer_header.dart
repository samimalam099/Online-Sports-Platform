import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../domain/entities/organizer_dashboard_data.dart';
import '../../domain/entities/organizer_profile.dart';
import 'notification_dropdown.dart';
import 'profile_dropdown.dart';

class OrganizerHeader extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final OrganizerProfile? organizer;
  final List<OrganizerNotificationItem> notifications;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onSelectMenuOption;
  final VoidCallback onClearNotifications;

  const OrganizerHeader({
    super.key,
    required this.title,
    required this.organizer,
    required this.notifications,
    required this.onSearchChanged,
    required this.onSelectMenuOption,
    required this.onClearNotifications,
  });

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isMobile = MediaQuery.of(context).size.width < 768;

    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_rounded),
        tooltip: 'Back to Home',
        onPressed: () {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          } else {
            context.go(AppRoutes.home);
          }
        },
      ),
      titleSpacing: 0,
      title: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: isDark ? Colors.white : AppColors.primary,
        ),
      ),
      actions: [
        // Search Box (Desktop & Tablet)
        if (!isMobile)
          Container(
            width: 220,
            height: 38,
            margin: const EdgeInsets.only(right: 12),
            child: TextField(
              onChanged: onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Search events, teams...',
                hintStyle: const TextStyle(fontSize: 12),
                prefixIcon: const Icon(Icons.search_rounded, size: 18),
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

        // Notifications Dropdown
        NotificationDropdown(
          notifications: notifications,
          onClearAll: onClearNotifications,
        ),
        const SizedBox(width: 8),

        // Profile Dropdown
        ProfileDropdown(
          organizer: organizer,
          onSelectOption: onSelectMenuOption,
        ),
        const SizedBox(width: 14),
      ],
    );
  }
}
