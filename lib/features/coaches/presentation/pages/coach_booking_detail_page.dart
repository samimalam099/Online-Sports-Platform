import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/coach_booking_price_calculator.dart';
import '../../domain/entities/coach_enums.dart';
import '../providers/coach_providers.dart';
import '../../../policies/presentation/widgets/cancellation_quote_modal.dart';

import '../../../../core/localization/app_localizations.dart';
class CoachBookingDetailPage extends ConsumerWidget {
  final String bookingId;

  const CoachBookingDetailPage({super.key, required this.bookingId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsAsync = ref.watch(myCoachBookingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Coach Booking Pass')),
      ),
      body: bookingsAsync.when(
        data: (bookings) {
          final booking = bookings.firstWhere(
            (b) => b.id == bookingId,
            orElse: () => throw Exception('Booking not found'),
          );

          final priceStr = CoachBookingPriceCalculator.formatPaiseToRupees(
              booking.totalAmountInPaise);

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

          return SingleChildScrollView(
            padding: AppSpacing.insetAllMd,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Header Status Badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    booking.status.displayName.toUpperCase(),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Booking Number & QR Code
                Card(
                  child: Padding(
                    padding: AppSpacing.insetAllLg,
                    child: Column(
                      children: [
                        Text(booking.bookingNumber,
                            style: AppTypography.h2.copyWith(
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.5)),
                        const SizedBox(height: AppSpacing.md),
                        Container(
                          padding: AppSpacing.insetAllMd,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: const Icon(Icons.qr_code_2,
                              size: 160, color: Colors.black),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                            context.tr('Show QR code to your coach at session start'),
                            style: TextStyle(
                                fontSize: 12, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Info Summary Card
                Card(
                  child: Padding(
                    padding: AppSpacing.insetAllMd,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(context.tr('Session Information'),
                            style: AppTypography.h3
                                .copyWith(fontWeight: FontWeight.bold)),
                        const Divider(),
                        _buildRow('Coach Name', booking.coachName),
                        _buildRow('Sport', booking.sportName),
                        _buildRow(
                            'Session Type', booking.coachingType.displayName),
                        _buildRow('Date', booking.date),
                        _buildRow('Time Slot',
                            '${booking.startTime} – ${booking.endTime}'),
                        if (booking.locationNotes != null &&
                            booking.locationNotes!.isNotEmpty)
                          _buildRow('Location Notes', booking.locationNotes!),
                        _buildRow('Payment ID', booking.paymentId),
                        _buildRow('Total Paid', priceStr, isBold: true),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Cancel Action Button
                if (booking.status == CoachBookingStatus.confirmed) ...[
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.cancel, color: AppColors.error),
                      label: Text(context.tr('Cancel Booking'),
                          style: TextStyle(color: AppColors.error)),
                      onPressed: () {
                        CancellationQuoteModal.show(
                          context,
                          bookingId: booking.id,
                          onCancelledSuccess: () {
                            ref.invalidate(myCoachBookingsProvider);
                            ref.invalidate(coachBookingDetailProvider(booking.id));
                            if (context.mounted) {
                              Navigator.pop(context);
                            }
                          },
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, __) => Center(child: Text(context.tr('Error: {err}', {'err': '$err'}))),
      ),
    );
  }

  Widget _buildRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary)),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
                color: isBold ? AppColors.primary : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
