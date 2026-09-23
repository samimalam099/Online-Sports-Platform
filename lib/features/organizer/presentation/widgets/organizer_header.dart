import 'package:flutter/material.dart';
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
              tooltip: 'Back to Organizer Dashboard',
              onPressed: onBackPressed,
            )
          : (hasDrawer
              ? IconButton(
                  icon: const Icon(Icons.menu_rounded),
                  tooltip: 'Open Menu',
                  onPressed: () => Scaffold.of(context).openDrawer(),
                )
              : null),
      titleSpacing: (isSubTab || hasDrawer) ? 0 : 16,
      title: Text(
        title,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 18,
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
                hintText: 'Search events...',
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

        NotificationDropdown(
          notifications: notifications,
          onClearAll: onClearNotifications,
        ),
        const SizedBox(width: 4),

        ProfileDropdown(
          organizer: organizer,
          onSelectOption: onSelectMenuOption,
        ),
        const SizedBox(width: 8),
      ],
    );
  }
}
