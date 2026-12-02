import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../domain/entities/sport_category.dart';

class SportChipWidget extends StatelessWidget {
  final SportCategory category;
  final bool isSelected;
  final VoidCallback onTap;

  const SportChipWidget({
    super.key,
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(context.tr(category.displayName)),
      selected: isSelected,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.primary,
      labelStyle: TextStyle(
        color: isSelected ? AppColors.darkBackground : null,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      checkmarkColor: AppColors.darkBackground,
      side: isSelected
          ? BorderSide.none
          : const BorderSide(color: AppColors.darkBorder),
    );
  }
}
