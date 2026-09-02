import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';

class OrganizerSidebar extends StatelessWidget {
  final String activeTab;
  final ValueChanged<String> onSelectTab;
  final VoidCallback onLogout;

  const OrganizerSidebar({
    super.key,
    required this.activeTab,
    required this.onSelectTab,
    required this.onLogout,
  });

  static const List<({String key, String label, IconData icon})> sidebarItems = [
    (key: 'dashboard', label: 'Dashboard', icon: Icons.grid_view_rounded),
    (key: 'events', label: 'My Events', icon: Icons.emoji_events_rounded),
    (key: 'create_event', label: 'Create Event', icon: Icons.add_circle_outline_rounded),
    (key: 'teams', label: 'Teams', icon: Icons.groups_rounded),
    (key: 'players', label: 'Players', icon: Icons.person_search_rounded),
    (key: 'matches', label: 'Matches', icon: Icons.sports_soccer_rounded),
    (key: 'fixtures', label: 'Fixtures', icon: Icons.calendar_month_rounded),
    (key: 'results', label: 'Results', icon: Icons.scoreboard_rounded),
    (key: 'rules', label: 'Rules & Regulations', icon: Icons.gavel_rounded),
    (key: 'notifications', label: 'Notifications', icon: Icons.notifications_none_rounded),
    (key: 'profile', label: 'Profile', icon: Icons.account_circle_outlined),
    (key: 'settings', label: 'Settings', icon: Icons.settings_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: 250,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        border: Border(
          right: BorderSide(
            color: isDark
                ? Colors.white.withAlpha(12)
                : const Color(0xFFE2E8F0),
            width: 1.0,
          ),
        ),
      ),
      child: Column(
        children: [
          // PlayXera Brand Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.bolt_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PLAYXERA',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.2,
                        color: isDark ? Colors.white : AppColors.primary,
                      ),
                    ),
                    Text(
                      'Organizer Hub',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryGreen,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Sidebar Items List
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
              children: sidebarItems.map((item) {
                final isSelected = activeTab == item.key;

                return Container(
                  margin: const EdgeInsets.only(bottom: 4),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary.withAlpha(isDark ? 40 : 20)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    border: isSelected
                        ? Border.all(color: AppColors.primary.withAlpha(60))
                        : null,
                  ),
                  child: ListTile(
                    dense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                    leading: Icon(
                      item.icon,
                      size: 20,
                      color: isSelected
                          ? AppColors.primary
                          : (isDark
                              ? AppColors.darkTextMuted
                              : const Color(0xFF64748B)),
                    ),
                    title: Text(
                      item.label,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.w500,
                        color: isSelected
                            ? AppColors.primary
                            : (isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.lightTextPrimary),
                      ),
                    ),
                    onTap: () => onSelectTab(item.key),
                  ),
                );
              }).toList(),
            ),
          ),

          // Logout Item
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(10),
            child: ListTile(
              dense: true,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              leading: const Icon(Icons.logout_rounded, color: Colors.red, size: 20),
              title: const Text(
                'Logout',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
              onTap: onLogout,
            ),
          ),
        ],
      ),
    );
  }
}
