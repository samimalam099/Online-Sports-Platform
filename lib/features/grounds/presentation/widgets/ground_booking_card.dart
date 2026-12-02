import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/ground_booking_price_calculator.dart';
import '../../domain/entities/ground_booking.dart';
import '../../domain/entities/ground_enums.dart';

import '../../../../core/localization/app_localizations.dart';
class GroundBookingCard extends StatelessWidget {
  final GroundBooking booking;
  final VoidCallback onTap;
  final VoidCallback? onCancel;

  const GroundBookingCard({
    super.key,
    required this.booking,
    required this.onTap,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final priceText = GroundBookingPriceCalculator.formatPaiseToRupees(
        booking.totalAmountInPaise);

    Color statusColor;
    switch (booking.status) {
      case GroundBookingStatus.confirmed:
        statusColor = AppColors.success;
        break;
      case GroundBookingStatus.cancelled:
        statusColor = Colors.red;
        break;
      case GroundBookingStatus.completed:
        statusColor = Colors.blue;
        break;
      default:
        statusColor = Colors.orange;
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: AppSpacing.insetAllMd,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header ID & Status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    booking.bookingNumber,
                    style: AppTypography.bodySmall.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      booking.status.displayName,
                      style: AppTypography.caption.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              // Venue Name
              Text(
                booking.venueName,
                style: AppTypography.h3.copyWith(fontWeight: FontWeight.bold),
              ),
              Text(
                '${booking.resourceName} • ${booking.sportName.toUpperCase()}',
                style: AppTypography.bodySmall
                    .copyWith(color: AppColors.textSecondary),
              ),
              const Divider(height: AppSpacing.md),
              // Date & Slot Time
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.calendar_today,
                          size: 14, color: AppColors.primary),
                      const SizedBox(width: 4),
                      Text(booking.date, style: AppTypography.bodySmall),
                      const SizedBox(width: 12),
                      const Icon(Icons.access_time,
                          size: 14, color: AppColors.primary),
                      const SizedBox(width: 4),
                      Text('${booking.startTime} – ${booking.endTime}',
                          style: AppTypography.bodySmall),
                    ],
                  ),
                  Text(
                    priceText,
                    style: AppTypography.h3.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              if (booking.selectedEquipments.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Equipment: ${booking.selectedEquipments.map((e) => e.name).join(', ')}',
                  style: AppTypography.caption
                      .copyWith(color: AppColors.textSecondary),
                ),
              ],
              if (booking.status == GroundBookingStatus.confirmed &&
                  onCancel != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: onCancel,
                    child: Text(context.tr('Cancel Booking'),
                        style: TextStyle(color: Colors.red)),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
