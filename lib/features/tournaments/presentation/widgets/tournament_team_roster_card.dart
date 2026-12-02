import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../domain/entities/sport_role_info.dart';

import '../../../../core/localization/app_localizations.dart';
class TournamentTeamRosterCard extends StatelessWidget {
  final List<Map<String, dynamic>> rosterPlayers;
  final List<SportRoleInfo> availableRoles;
  final VoidCallback onAddPlayerPressed;
  final void Function(int index, SportRoleInfo newRole) onRoleChanged;
  final void Function(int index) onRemovePlayer;

  const TournamentTeamRosterCard({
    super.key,
    required this.rosterPlayers,
    required this.availableRoles,
    required this.onAddPlayerPressed,
    required this.onRoleChanged,
    required this.onRemovePlayer,
  });

  @override
  Widget build(BuildContext context) {
    if (rosterPlayers.isEmpty) {
      return Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: AppColors.primary.withAlpha(80),
            width: 1.5,
          ),
        ),
        color: AppColors.primary.withAlpha(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onAddPlayerPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(30),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person_search_rounded,
                    size: 32,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  context.tr('Tap Here to Search & Add Players'),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.tr('1-Tap to search registered Playxera accounts by Name or PX-IND Player ID.'),
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: rosterPlayers.length,
      itemBuilder: (context, index) {
        final p = rosterPlayers[index];
        final roleName = p['role'] ?? 'Player';
        final playerCode = p['playerCode'] ?? '';
        final matchedRole = availableRoles.firstWhere(
          (r) => r.role == roleName,
          orElse: () => SportRoleInfo(
            role: roleName,
            icon: '🏃',
            description: context.tr('Team Player'),
          ),
        );

        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: AppColors.primary.withAlpha(30),
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              p['name'] ?? context.tr('Player Name'),
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.check_circle_rounded,
                            size: 14,
                            color: Colors.green,
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Wrap(
                        spacing: 6,
                        runSpacing: 2,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withAlpha(20),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              playerCode,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          PopupMenuButton<SportRoleInfo>(
                            tooltip: context.tr('Change Player Category/Role'),
                            initialValue: matchedRole,
                            onSelected: (newRole) =>
                                onRoleChanged(index, newRole),
                            itemBuilder: (ctx) => availableRoles
                                .map(
                                  (r) => PopupMenuItem(
                                    value: r,
                                    child: Row(
                                      children: [
                                        Text(
                                          r.icon,
                                          style: const TextStyle(fontSize: 14),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          r.role,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          '(${r.description})',
                                          style: const TextStyle(
                                            fontSize: 10,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                                .toList(),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    matchedRole.icon,
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    roleName,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(width: 2),
                                  const Icon(
                                    Icons.arrow_drop_down,
                                    color: Colors.white,
                                    size: 14,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (p['contactNo'] != null &&
                              p['contactNo'].toString().isNotEmpty)
                            Text(
                              '• ${p['contactNo']}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.grey,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.red,
                    size: 20,
                  ),
                  onPressed: () => onRemovePlayer(index),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
