import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';

class QuickActionItemData {
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  final bool isPrimary;

  const QuickActionItemData({
    required this.title,
    required this.icon,
    required this.onTap,
    this.isPrimary = false,
  });
}

class QuickActionCardWidget extends StatelessWidget {
  final QuickActionItemData data;

  const QuickActionCardWidget({
    super.key,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      onTap: data.onTap,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      backgroundColor: data.isPrimary
          ? AppColors.primary.withAlpha(30)
          : theme.cardTheme.color,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: data.isPrimary
                  ? AppColors.primary
                  : AppColors.primary.withAlpha(25),
              shape: BoxShape.circle,
            ),
            child: Icon(
              data.icon,
              size: 22,
              color:
                  data.isPrimary ? AppColors.darkBackground : AppColors.primary,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              data.title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: data.isPrimary ? AppColors.primary : null,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }
}
