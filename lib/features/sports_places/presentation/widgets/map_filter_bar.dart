import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../domain/entities/place_type.dart';
import '../providers/sports_place_providers.dart';

class MapFilterBar extends ConsumerWidget {
  const MapFilterBar({super.key});

  static const List<double> _radii = [1.0, 5.0, 10.0, 25.0, 50.0];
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
    final selectedType = ref.watch(selectedPlaceTypeFilterProvider);
    final selectedRadius = ref.watch(selectedRadiusProvider);
    final selectedSport = ref.watch(selectedSportPlaceFilterProvider);
    final mode = ref.watch(mapDisplayModeProvider);

    return Column(
      children: [
        // Mode Switcher & Radius Selector Bar
        Row(
          children: [
            // Map / List Segmented Control
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.darkBorder),
              ),
              child: Row(
                children: [
                  _buildSegmentButton(
                    context,
                    ref,
                    title: 'Map',
                    icon: Icons.map_rounded,
                    isSelected: mode == MapDisplayMode.map,
                    targetMode: MapDisplayMode.map,
                  ),
                  _buildSegmentButton(
                    context,
                    ref,
                    title: 'List',
                    icon: Icons.format_list_bulleted_rounded,
                    isSelected: mode == MapDisplayMode.list,
                    targetMode: MapDisplayMode.list,
                  ),
                ],
              ),
            ),
            const Spacer(),

            // Radius Selector Dropdown Chip
            PopupMenuButton<double>(
              initialValue: selectedRadius,
              onSelected: (radius) {
                ref.read(selectedRadiusProvider.notifier).state = radius;
              },
              itemBuilder: (ctx) => _radii.map((r) {
                return PopupMenuItem<double>(
                  value: r,
                  child: Text('${r.toInt()} km radius'),
                );
              }).toList(),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.primary),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.radar_rounded,
                        size: 16, color: AppColors.primary),
                    AppSpacing.gapXs,
                    Text(
                      '${selectedRadius.toInt()} km',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    const Icon(Icons.arrow_drop_down_rounded,
                        color: AppColors.primary),
                  ],
                ),
              ),
            ),
          ],
        ),
        AppSpacing.gapSm,

        // Facility Type Chips (All, Academies, Grounds, Coaches)
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: PlaceType.values.map((type) {
              final isSelected = selectedType == type;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(type.displayName),
                  selected: isSelected,
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    color: isSelected ? AppColors.darkBackground : null,
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                  onSelected: (_) {
                    ref.read(selectedPlaceTypeFilterProvider.notifier).state =
                        type;
                  },
                ),
              );
            }).toList(),
          ),
        ),
        AppSpacing.gapXs,

        // Sport Filter Chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _sportsList.map((sport) {
              final isSelected =
                  selectedSport.toLowerCase() == sport.toLowerCase();
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(sport == 'all' ? 'All Sports' : sport),
                  selected: isSelected,
                  selectedColor: AppColors.secondary,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : null,
                    fontSize: 12,
                  ),
                  onSelected: (_) {
                    ref.read(selectedSportPlaceFilterProvider.notifier).state =
                        sport;
                  },
                ),
              );
            }).toList(),
          ),
        ),
      ],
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
    return InkWell(
      onTap: () => ref.read(mapDisplayModeProvider.notifier).state = targetMode,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected
                  ? AppColors.darkBackground
                  : AppColors.darkTextPrimary,
            ),
            AppSpacing.gapXs,
            Text(
              title,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected
                    ? AppColors.darkBackground
                    : AppColors.darkTextPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
