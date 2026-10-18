import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';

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

  static const List<({String key, String labelKey, IconData icon})> sidebarItems = [
    (key: 'dashboard', labelKey: 'dashboard', icon: Icons.grid_view_rounded),
    (key: 'events', labelKey: 'my_events', icon: Icons.emoji_events_rounded),
    (key: 'create_event', labelKey: 'create_event', icon: Icons.add_circle_outline_rounded),
    (key: 'teams', labelKey: 'teams', icon: Icons.groups_rounded),
    (key: 'registrations', labelKey: 'team_approvals', icon: Icons.how_to_reg_rounded),
    (key: 'players', labelKey: 'players', icon: Icons.person_search_rounded),
    (key: 'matches', labelKey: 'matches', icon: Icons.sports_soccer_rounded),
    (key: 'fixtures', labelKey: 'fixtures', icon: Icons.calendar_month_rounded),
    (key: 'results', labelKey: 'results', icon: Icons.scoreboard_rounded),
    (key: 'rules', labelKey: 'rules_regulations', icon: Icons.gavel_rounded),
    (key: 'wallet', labelKey: 'wallet_payouts', icon: Icons.account_balance_wallet_rounded),
    (key: 'notifications', labelKey: 'notifications', icon: Icons.notifications_none_rounded),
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
                      context.tr('organizer_hub'),
                      style: const TextStyle(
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
                      context.tr(item.labelKey),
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

        ],
      ),
    );
  }
}
