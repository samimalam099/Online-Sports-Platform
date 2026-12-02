import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/product_variant.dart';

import '../../../../core/localization/app_localizations.dart';
class VariantSelectorWidget extends StatelessWidget {
  final List<ProductVariant> variants;
  final ProductVariant? selectedVariant;
  final ValueChanged<ProductVariant> onVariantSelected;

  const VariantSelectorWidget({
    super.key,
    required this.variants,
    required this.selectedVariant,
    required this.onVariantSelected,
  });

  @override
  Widget build(BuildContext context) {
    if (variants.isEmpty) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.tr('Select Variant / Size'), style: AppTypography.h3),
        AppSpacing.gapSm,
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: variants.map((v) {
            final isSelected = selectedVariant?.id == v.id;
            return ChoiceChip(
              label: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    v.name,
                    style: TextStyle(
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected ? Colors.white : Colors.black,
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    '₹${v.priceInRupees.toStringAsFixed(0)}',
                    style: TextStyle(
                      fontSize: 10,
                      color: isSelected ? Colors.white70 : Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
              selected: isSelected,
              selectedColor: AppColors.primary,
              onSelected: (selected) {
                if (selected) onVariantSelected(v);
              },
            );
          }).toList(),
        ),
      ],
    );
  }
}
