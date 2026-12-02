import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/academy_batch.dart';

import '../../../../core/localization/app_localizations.dart';
class BatchCardWidget extends StatelessWidget {
  final AcademyBatch batch;

  const BatchCardWidget({
    super.key,
    required this.batch,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isFull = batch.availableSeats <= 0;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  batch.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withAlpha(30),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  batch.level,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.secondary,
                  ),
                ),
              ),
            ],
          ),
          AppSpacing.gapSm,

          // Days & Timings
          Row(
            children: [
              const Icon(Icons.calendar_today_rounded,
                  size: 16, color: AppColors.primary),
              AppSpacing.gapXs,
              Text(
                batch.days.join(' / '),
                style: theme.textTheme.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const Text(' • '),
              const Icon(Icons.access_time_rounded,
                  size: 16, color: AppColors.primary),
              AppSpacing.gapXs,
              Text(
                '${batch.startTime} – ${batch.endTime}',
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
          AppSpacing.gapSm,

          // Coach Name
          if (batch.coachName != null) ...[
            Row(
              children: [
                const Icon(Icons.person_outline_rounded,
                    size: 16, color: AppColors.darkTextMuted),
                AppSpacing.gapXs,
                Text(
                  context.tr('Coach: {coachName}', {'coachName': '${batch.coachName!}'}),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
            AppSpacing.gapSm,
          ],

          // Seats Indicator
          Row(
            children: [
              Icon(
                Icons.event_seat_rounded,
                size: 16,
                color: isFull ? AppColors.error : AppColors.success,
              ),
              AppSpacing.gapXs,
              Text(
                isFull
                    ? context.tr('Batch Full')
                    : context.tr('{availableSeats}/{capacity} seats available', {'availableSeats': '${batch.availableSeats}', 'capacity': '${batch.capacity}'}),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isFull ? AppColors.error : AppColors.success,
                ),
              ),
            ],
          ),
          AppSpacing.gapMd,

          // Price & Join Action
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '₹${batch.price.toInt()}/${batch.pricePeriod}',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              AppButton(
                text: isFull ? context.tr('Full') : context.tr('Join Academy'),
                onPressed: isFull
                    ? null
                    : () {
                        context.push(
                          '/academies/${batch.academyId}/join',
                          extra: {
                            'slotTime': '${batch.startTime} - ${batch.endTime}',
                            'slotLabel': batch.name,
                            'fee': batch.price,
                            'slotId': batch.id,
                            'monthsCount': 1,
                          },
                        );
                      },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
