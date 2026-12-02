import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/user_role.dart';

import '../../../../core/localization/app_localizations.dart';
class RoleCardWidget extends StatelessWidget {
  final UserRole role;
  final bool isSelected;
  final VoidCallback onTap;

  const RoleCardWidget({
    super.key,
    required this.role,
    required this.isSelected,
    required this.onTap,
  });

  IconData get _icon {
    switch (role) {
      case UserRole.player:
        return Icons.sports_score_rounded;
      case UserRole.captain:
        return Icons.groups_rounded;
      case UserRole.coach:
        return Icons.sports_rounded;
      case UserRole.academyOwner:
        return Icons.school_rounded;
      case UserRole.groundOwner:
        return Icons.stadium_rounded;
      case UserRole.organizer:
        return Icons.emoji_events_rounded;
      case UserRole.seller:
        return Icons.shopping_bag_rounded;
      case UserRole.admin:
        return Icons.admin_panel_settings_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      child: AppCard(
        onTap: onTap,
        backgroundColor: isSelected
            ? AppColors.primary.withAlpha(25)
            : theme.cardTheme.color,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: AppSpacing.insetAllSm,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary
                    : AppColors.primary.withAlpha(30),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _icon,
                color:
                    isSelected ? AppColors.darkBackground : AppColors.primary,
                size: 24,
              ),
            ),
            AppSpacing.gapMd,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Text(
                            context.tr(role.displayName),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: isSelected ? AppColors.primary : null,
                            ),
                          ),
                          if (role == UserRole.organizer) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.orange.withAlpha(30),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                    color: Colors.orange.withAlpha(100),
                                    width: 0.5),
                              ),
                              child: Text(
                                context.tr('Exclusive Role'),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.orange,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (isSelected)
                        const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.primary,
                          size: 20,
                        ),
                    ],
                  ),
                  AppSpacing.gapXs,
                  Text(
                    role.description,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
