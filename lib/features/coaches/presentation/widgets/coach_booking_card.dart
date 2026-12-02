import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/coach_booking_price_calculator.dart';
import '../../domain/entities/coach_booking.dart';
import '../../domain/entities/coach_enums.dart';

import '../../../../core/localization/app_localizations.dart';
class CoachBookingCard extends StatelessWidget {
  final CoachBooking booking;
  final VoidCallback? onCancel;

  const CoachBookingCard({
    super.key,
    required this.booking,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    Color statusColor;
    switch (booking.status) {
      case CoachBookingStatus.confirmed:
        statusColor = AppColors.success;
        break;
      case CoachBookingStatus.completed:
        statusColor = AppColors.info;
        break;
      case CoachBookingStatus.cancelled:
        statusColor = AppColors.error;
        break;
      default:
        statusColor = AppColors.warning;
    }

    final priceStr = CoachBookingPriceCalculator.formatPaiseToRupees(
        booking.totalAmountInPaise);

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () => context.push('/coach-booking/${booking.id}'),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: AppSpacing.insetAllMd,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    booking.bookingNumber,
                    style: AppTypography.bodySmall
                        .copyWith(fontWeight: FontWeight.bold),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      booking.status.displayName.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: statusColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                booking.coachName,
                style: AppTypography.h3.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 2),
              Text(
                '${booking.sportName} • ${booking.coachingType.displayName}',
                style:
                    AppTypography.bodySmall.copyWith(color: AppColors.primary),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  const Icon(Icons.calendar_today,
                      size: 14, color: AppColors.textSecondary),
                  const SizedBox(width: 4),
                  Text(booking.date, style: AppTypography.bodySmall),
                  const SizedBox(width: 12),
                  const Icon(Icons.access_time,
                      size: 14, color: AppColors.textSecondary),
                  const SizedBox(width: 4),
                  Text('${booking.startTime} – ${booking.endTime}',
                      style: AppTypography.bodySmall),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    priceStr,
                    style:
                        AppTypography.h3.copyWith(fontWeight: FontWeight.bold),
                  ),
                  Row(
                    children: [
                      if (booking.status == CoachBookingStatus.confirmed &&
                          onCancel != null)
                        TextButton(
                          onPressed: onCancel,
                          child: Text(context.tr('Cancel'),
                              style: TextStyle(color: AppColors.error)),
                        ),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.qr_code, size: 16),
                        label: Text(context.tr('View Pass'),
                            style: TextStyle(fontSize: 12)),
                        onPressed: () =>
                            context.push('/coach-booking/${booking.id}'),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
