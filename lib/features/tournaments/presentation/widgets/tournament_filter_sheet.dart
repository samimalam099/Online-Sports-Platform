import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/tournament_enums.dart';
import '../providers/tournament_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class TournamentFilterSheet extends ConsumerStatefulWidget {
  const TournamentFilterSheet({super.key});

  @override
  ConsumerState<TournamentFilterSheet> createState() =>
      _TournamentFilterSheetState();
}

class _TournamentFilterSheetState extends ConsumerState<TournamentFilterSheet> {
  late TournamentStatus? _selectedStatus;
  late TournamentType? _selectedType;
  late RegistrationType? _selectedRegType;
  late bool _onlyVerified;

  @override
  void initState() {
    super.initState();
    final filter = ref.read(tournamentFilterProvider);
    _selectedStatus = filter.status;
    _selectedType = filter.tournamentType;
    _selectedRegType = filter.registrationType;
    _onlyVerified = filter.onlyVerifiedOrganizer;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.insetAllMd,
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(context.tr('Filter Tournaments'), style: AppTypography.h2),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _selectedStatus = null;
                      _selectedType = null;
                      _selectedRegType = null;
                      _onlyVerified = false;
                    });
                  },
                  child: Text(context.tr('Reset')),
                ),
              ],
            ),
            const Divider(),
            AppSpacing.gapSm,

            // Status Filter
            Text(context.tr('Tournament Status'), style: AppTypography.h3),
            AppSpacing.gapSm,
            Wrap(
              spacing: 8,
              children: TournamentStatus.values.map((status) {
                final isSelected = _selectedStatus == status;
                return ChoiceChip(
                  label: Text(status.label),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      _selectedStatus = selected ? status : null;
                    });
                  },
                );
              }).toList(),
            ),
            AppSpacing.gapMd,

            // Registration Type
            Text(context.tr('Registration Type'), style: AppTypography.h3),
            AppSpacing.gapSm,
            Wrap(
              spacing: 8,
              children: RegistrationType.values.map((type) {
                final isSelected = _selectedRegType == type;
                return ChoiceChip(
                  label: Text(type.label),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      _selectedRegType = selected ? type : null;
                    });
                  },
                );
              }).toList(),
            ),
            AppSpacing.gapMd,

            // Verified Organizer Toggle
            SwitchListTile(
              title: Text(context.tr('Verified Organizers Only')),
              subtitle:
                  Text(context.tr('Filter for officially verified sports bodies')),
              value: _onlyVerified,
              onChanged: (val) {
                setState(() {
                  _onlyVerified = val;
                });
              },
            ),
            AppSpacing.gapLg,

            // Apply Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () {
                  final currentFilter = ref.read(tournamentFilterProvider);
                  ref.read(tournamentFilterProvider.notifier).state =
                      currentFilter.copyWith(
                    status: _selectedStatus,
                    tournamentType: _selectedType,
                    registrationType: _selectedRegType,
                    onlyVerifiedOrganizer: _onlyVerified,
                  );
                  Navigator.pop(context);
                },
                child: Text(context.tr('Apply Filters'),
                    style: TextStyle(
                        color: AppColors.darkBackground,
                        fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
