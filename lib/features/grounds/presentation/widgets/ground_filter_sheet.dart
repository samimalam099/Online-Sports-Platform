import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/ground_enums.dart';
import '../../domain/entities/venue_filter.dart';

import '../../../../core/localization/app_localizations.dart';
class GroundFilterSheet extends ConsumerStatefulWidget {
  final VenueFilter initialFilter;
  final ValueChanged<VenueFilter> onApply;

  const GroundFilterSheet({
    super.key,
    required this.initialFilter,
    required this.onApply,
  });

  @override
  ConsumerState<GroundFilterSheet> createState() => _GroundFilterSheetState();
}

class _GroundFilterSheetState extends ConsumerState<GroundFilterSheet> {
  late String? _selectedSport;
  late IndoorOutdoorType? _selectedEnvironment;
  late double _distanceRadius;
  late bool _onlyVerified;
  late List<String> _selectedFacilities;

  final List<String> _sportsList = [
    'all',
    'badminton',
    'tennis',
    'cricket',
    'football',
    'basketball',
    'pickleball',
    'table-tennis',
    'athletics'
  ];

  final List<String> _facilitiesList = [
    'Parking',
    'Changing Room',
    'Washroom',
    'Drinking Water',
    'Equipment Rental',
    'Floodlights',
    'Air Conditioning',
    'CCTV',
    'Seating'
  ];

  @override
  void initState() {
    super.initState();
    _selectedSport = widget.initialFilter.sportId;
    _selectedEnvironment = widget.initialFilter.indoorOutdoor;
    _distanceRadius = widget.initialFilter.maxDistanceKm;
    _onlyVerified = widget.initialFilter.onlyVerified;
    _selectedFacilities = List.from(widget.initialFilter.selectedFacilities);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      padding: AppSpacing.insetAllMd,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(context.tr('Filter Venues'),
                  style:
                      AppTypography.h2.copyWith(fontWeight: FontWeight.bold)),
              TextButton(
                onPressed: () {
                  setState(() {
                    _selectedSport = null;
                    _selectedEnvironment = null;
                    _distanceRadius = 50.0;
                    _onlyVerified = false;
                    _selectedFacilities.clear();
                  });
                },
                child: Text(context.tr('Reset All')),
              ),
            ],
          ),
          const Divider(),
          Expanded(
            child: ListView(
              children: [
                // Environment (Indoor / Outdoor / Both)
                Text(context.tr('Environment'),
                    style:
                        AppTypography.h3.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: Text(context.tr('All')),
                      selected: _selectedEnvironment == null,
                      onSelected: (val) {
                        setState(() => _selectedEnvironment = null);
                      },
                    ),
                    ...IndoorOutdoorType.values.map((env) {
                      return ChoiceChip(
                        label: Text(context.tr(env.displayName)),
                        selected: _selectedEnvironment == env,
                        onSelected: (val) {
                          setState(() {
                            _selectedEnvironment = val ? env : null;
                          });
                        },
                      );
                    }),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),

                // Sport Selection
                Text(context.tr('Select Sport'),
                    style:
                        AppTypography.h3.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: 8,
                  children: _sportsList.map((sport) {
                    final isSelected = (_selectedSport == sport) ||
                        (sport == 'all' &&
                            (_selectedSport == null ||
                                _selectedSport == 'all'));
                    return ChoiceChip(
                      label: Text(context.tr(sport).toUpperCase()),
                      selected: isSelected,
                      onSelected: (val) {
                        setState(() {
                          _selectedSport = sport == 'all' ? null : sport;
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppSpacing.md),

                // Distance Radius
                Text(context.tr('Distance Radius: {toInt} km', {'toInt': '${_distanceRadius.toInt()}'}),
                    style:
                        AppTypography.h3.copyWith(fontWeight: FontWeight.w600)),
                Slider(
                  value: _distanceRadius,
                  min: 1.0,
                  max: 50.0,
                  divisions: 49,
                  label: context.tr('{toInt} km', {'toInt': '${_distanceRadius.toInt()}'}),
                  onChanged: (val) {
                    setState(() => _distanceRadius = val);
                  },
                ),
                const SizedBox(height: AppSpacing.md),

                // Only Verified Toggle
                SwitchListTile(
                  title: Text(context.tr('Verified Venues Only')),
                  value: _onlyVerified,
                  onChanged: (val) => setState(() => _onlyVerified = val),
                  activeColor: AppColors.primary,
                ),
                const SizedBox(height: AppSpacing.md),

                // Facilities Checklist
                Text(context.tr('Facilities'),
                    style:
                        AppTypography.h3.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: _facilitiesList.map((fac) {
                    final isChecked = _selectedFacilities.contains(fac);
                    return FilterChip(
                      label: Text(fac),
                      selected: isChecked,
                      onSelected: (val) {
                        setState(() {
                          if (val) {
                            _selectedFacilities.add(fac);
                          } else {
                            _selectedFacilities.remove(fac);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          // Apply Button
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () {
                final newFilter = widget.initialFilter.copyWith(
                  sportId: _selectedSport,
                  indoorOutdoor: _selectedEnvironment,
                  maxDistanceKm: _distanceRadius,
                  onlyVerified: _onlyVerified,
                  selectedFacilities: _selectedFacilities,
                );
                widget.onApply(newFilter);
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: Text(context.tr('Apply Filters')),
            ),
          ),
        ],
      ),
    );
  }
}
