import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/product_filter.dart';
import '../providers/marketplace_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class ProductFilterSheet extends ConsumerStatefulWidget {
  const ProductFilterSheet({super.key});

  @override
  ConsumerState<ProductFilterSheet> createState() => _ProductFilterSheetState();
}

class _ProductFilterSheetState extends ConsumerState<ProductFilterSheet> {
  late ProductFilter _tempFilter;

  @override
  void initState() {
    super.initState();
    _tempFilter = ref.read(productFilterProvider);
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(marketplaceCategoriesProvider);

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(context.tr('Filter Products'), style: AppTypography.h2),
              TextButton(
                onPressed: () {
                  setState(() {
                    _tempFilter = const ProductFilter();
                  });
                },
                child: Text(context.tr('Reset All')),
              ),
            ],
          ),
          AppSpacing.gapMd,

          // Sport Selector
          Text(context.tr('Sport'), style: AppTypography.h3),
          AppSpacing.gapXs,
          Wrap(
            spacing: 8,
            children: [
              'cricket',
              'football',
              'tennis',
              'badminton',
              'basketball',
              'athletics'
            ].map((sportId) {
              final isSelected = _tempFilter.sportId == sportId;
              return ChoiceChip(
                label: Text(context.tr(sportId).toUpperCase()),
                selected: isSelected,
                selectedColor: AppColors.primary,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : Colors.black,
                  fontSize: 12,
                ),
                onSelected: (selected) {
                  setState(() {
                    _tempFilter = _tempFilter.copyWith(
                      sportId: selected ? sportId : null,
                    );
                  });
                },
              );
            }).toList(),
          ),
          AppSpacing.gapMd,

          // Category Selector
          Text(context.tr('Category'), style: AppTypography.h3),
          AppSpacing.gapXs,
          categoriesAsync.when(
            data: (cats) {
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: cats.map((cat) {
                    final isSelected = _tempFilter.categoryId == cat.id;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: FilterChip(
                        label: Text(context.tr(cat.name)),
                        selected: isSelected,
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : Colors.black,
                          fontSize: 12,
                        ),
                        onSelected: (selected) {
                          setState(() {
                            _tempFilter = _tempFilter.copyWith(
                              categoryId: selected ? cat.id : null,
                            );
                          });
                        },
                      ),
                    );
                  }).toList(),
                ),
              );
            },
            loading: () => const CircularProgressIndicator(),
            error: (_, __) => const SizedBox(),
          ),
          AppSpacing.gapMd,

          // Toggles
          CheckboxListTile(
            title: Text(context.tr('In-Stock Products Only')),
            value: _tempFilter.stockOnly,
            onChanged: (val) {
              setState(() {
                _tempFilter = _tempFilter.copyWith(stockOnly: val ?? false);
              });
            },
          ),
          CheckboxListTile(
            title: Text(context.tr('Discounted Offers Only')),
            value: _tempFilter.discountOnly,
            onChanged: (val) {
              setState(() {
                _tempFilter = _tempFilter.copyWith(discountOnly: val ?? false);
              });
            },
          ),
          AppSpacing.gapMd,

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                ref.read(productFilterProvider.notifier).state = _tempFilter;
                Navigator.pop(context);
              },
              child: Text(context.tr('Apply Filters')),
            ),
          ),
        ],
      ),
    );
  }
}
