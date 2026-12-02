import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/coach_enums.dart';
import '../../domain/entities/coach_filter.dart';
import '../providers/coach_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class CoachFilterSheet extends ConsumerStatefulWidget {
  const CoachFilterSheet({super.key});

  @override
  ConsumerState<CoachFilterSheet> createState() => _CoachFilterSheetState();
}

class _CoachFilterSheetState extends ConsumerState<CoachFilterSheet> {
  late CoachFilter _tempFilter;

  @override
  void initState() {
    super.initState();
    _tempFilter = ref.read(coachFilterProvider);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.insetAllLg,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(context.tr('Filter Coaches'),
                    style:
                        AppTypography.h2.copyWith(fontWeight: FontWeight.bold)),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _tempFilter = const CoachFilter();
                    });
                  },
                  child: Text(context.tr('Reset All')),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: AppSpacing.md),

            // Verified Only Toggle
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.tr('Verified Coaches Only'),
                  style: TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(context.tr('Only coaches with verified credentials')),
              value: _tempFilter.onlyVerified,
              onChanged: (val) {
                setState(() {
                  _tempFilter = _tempFilter.copyWith(onlyVerified: val);
                });
              },
            ),
            const SizedBox(height: AppSpacing.md),

            // Coaching Types
            Text(context.tr('Coaching Type'),
                style: AppTypography.h3.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: 8,
              children: CoachingType.values.map((type) {
                final selected =
                    _tempFilter.selectedCoachingTypes.contains(type);
                return FilterChip(
                  label: Text(context.tr(type.displayName)),
                  selected: selected,
                  onSelected: (val) {
                    final current = List<CoachingType>.from(
                        _tempFilter.selectedCoachingTypes);
                    if (val) {
                      current.add(type);
                    } else {
                      current.remove(type);
                    }
                    setState(() {
                      _tempFilter =
                          _tempFilter.copyWith(selectedCoachingTypes: current);
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.md),

            // Minimum Experience
            Text(context.tr('Minimum Experience'),
                style: AppTypography.h3.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: 8,
              children: [0, 3, 6, 10].map((yrs) {
                final label = yrs == 0 ? 'Any' : '$yrs+ Years';
                final selected = _tempFilter.minExperienceYears == yrs ||
                    (yrs == 0 && _tempFilter.minExperienceYears == null);
                return ChoiceChip(
                  label: Text(label),
                  selected: selected,
                  onSelected: (val) {
                    if (val) {
                      setState(() {
                        _tempFilter = _tempFilter.copyWith(
                            minExperienceYears: yrs == 0 ? null : yrs);
                      });
                    }
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.md),

            // Rating
            Text(context.tr('Minimum Rating'),
                style: AppTypography.h3.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: 8,
              children: [0.0, 4.0, 4.5, 4.8].map((rating) {
                final label = rating == 0.0 ? 'Any' : '⭐ $rating+';
                final selected = _tempFilter.minRating == rating ||
                    (rating == 0.0 && _tempFilter.minRating == null);
                return ChoiceChip(
                  label: Text(label),
                  selected: selected,
                  onSelected: (val) {
                    if (val) {
                      setState(() {
                        _tempFilter = _tempFilter.copyWith(
                            minRating: rating == 0.0 ? null : rating);
                      });
                    }
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Apply Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  ref.read(coachFilterProvider.notifier).state = _tempFilter;
                  Navigator.pop(context);
                },
                child: Text(context.tr('Apply Filters'),
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
