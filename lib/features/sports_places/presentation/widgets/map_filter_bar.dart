import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../domain/entities/place_type.dart';
import '../providers/sports_place_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class RadiusSelectorChip extends ConsumerWidget {
  const RadiusSelectorChip({super.key});

  static const List<({double value, String label})> _radiusOptions = [
    (value: 10.0, label: '10 km radius'),
    (value: 25.0, label: '25 km radius'),
    (value: 50.0, label: '50 km radius (Default)'),
    (value: 100.0, label: '100 km radius'),
    (value: double.infinity, label: 'All Grounds (Any Distance)'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedRadius = ref.watch(selectedRadiusProvider);

    final displayLabel = selectedRadius.isInfinite || selectedRadius >= 1000
        ? 'All'
        : '${selectedRadius.toInt()} km';

    return PopupMenuButton<double>(
      initialValue: selectedRadius,
      onSelected: (radius) {
        ref.read(selectedRadiusProvider.notifier).state = radius;
      },
      itemBuilder: (ctx) => _radiusOptions.map((opt) {
        final isSelected = opt.value == selectedRadius;
        return PopupMenuItem<double>(
          value: opt.value,
          child: Row(
            children: [
              Icon(
                isSelected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                size: 16,
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
              ),
              const SizedBox(width: 8),
              Text(
                opt.label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? AppColors.primary : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        );
      }).toList(),
      child: Container(
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: AppColors.primary.withAlpha(18),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.primary.withAlpha(150), width: 1.2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.near_me_rounded, size: 15, color: AppColors.primary),
            const SizedBox(width: 4),
            Text(
              displayLabel,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 2),
            const Icon(Icons.arrow_drop_down_rounded,
                size: 18, color: AppColors.primary),
          ],
        ),
      ),
    );
  }
}

class MapListSegmentControl extends ConsumerWidget {
  const MapListSegmentControl({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(mapDisplayModeProvider);

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.darkBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildSegmentButton(
            context,
            ref,
            title: context.tr('Map'),
            icon: Icons.map_rounded,
            isSelected: mode == MapDisplayMode.map,
            targetMode: MapDisplayMode.map,
          ),
          _buildSegmentButton(
            context,
            ref,
            title: context.tr('List'),
            icon: Icons.format_list_bulleted_rounded,
            isSelected: mode == MapDisplayMode.list,
            targetMode: MapDisplayMode.list,
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentButton(
    BuildContext context,
    WidgetRef ref, {
    required String title,
    required IconData icon,
    required bool isSelected,
    required MapDisplayMode targetMode,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: () => ref.read(mapDisplayModeProvider.notifier).state = targetMode,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected
                  ? Colors.white
                  : (isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary),
            ),
            const SizedBox(width: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected
                    ? Colors.white
                    : (isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.lightTextPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FacilityTypeFilterChips extends ConsumerWidget {
  const FacilityTypeFilterChips({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedType = ref.watch(selectedPlaceTypeFilterProvider);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: PlaceType.values.map((type) {
          final isSelected = selectedType == type;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              visualDensity: VisualDensity.compact,
              label: Text(context.tr(type.displayName)),
              selected: isSelected,
              selectedColor: AppColors.primary,
              checkmarkColor: Colors.white,
              backgroundColor: Theme.of(context).cardTheme.color,
              elevation: 2,
              shadowColor: Colors.black.withAlpha(20),
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : AppColors.lightTextPrimary,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              onSelected: (_) {
                ref.read(selectedPlaceTypeFilterProvider.notifier).state = type;
              },
            ),
          );
        }).toList(),
      ),
    );
  }
}

class SportFilterChips extends ConsumerWidget {
  const SportFilterChips({super.key});

  static const List<String> _sportsList = [
    'all',
    'Cricket',
    'Football',
    'Badminton',
    'Tennis',
    'Basketball',
    'Pickleball',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedSport = ref.watch(selectedSportPlaceFilterProvider);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: _sportsList.map((sport) {
          final isSelected = selectedSport.toLowerCase() == sport.toLowerCase();
          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: ChoiceChip(
              visualDensity: VisualDensity.compact,
              label: Text(sport == 'all' ? context.tr('All Sports') : sport),
              selected: isSelected,
              selectedColor: AppColors.primary,
              checkmarkColor: Colors.white,
              backgroundColor: Theme.of(context).cardTheme.color,
              elevation: 2,
              shadowColor: Colors.black.withAlpha(20),
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : AppColors.lightTextPrimary,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              onSelected: (_) {
                ref.read(selectedSportPlaceFilterProvider.notifier).state =
                    sport;
              },
            ),
          );
        }).toList(),
      ),
    );
  }
}

class MapFilterBar extends StatelessWidget {
  const MapFilterBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: const [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            MapListSegmentControl(),
            RadiusSelectorChip(),
          ],
        ),
        SizedBox(height: 8),
        FacilityTypeFilterChips(),
        SizedBox(height: 6),
        SportFilterChips(),
      ],
    );
  }
}
