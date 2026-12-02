import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/coach_booking_price_calculator.dart';
import '../../domain/entities/coach_booking.dart';

import '../../../../core/localization/app_localizations.dart';
class CoachBookingConfirmationPage extends StatelessWidget {
  final CoachBooking booking;

  const CoachBookingConfirmationPage({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    final priceStr = CoachBookingPriceCalculator.formatPaiseToRupees(
        booking.totalAmountInPaise);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Booking Confirmation')),
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: AppSpacing.insetAllLg,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Success Icon
              Container(
                padding: AppSpacing.insetAllLg,
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle,
                  color: AppColors.success,
                  size: 64,
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              Text(context.tr('COACH BOOKING CONFIRMED ✓'),
                  style: AppTypography.h2.copyWith(
                      fontWeight: FontWeight.bold, color: AppColors.success)),
              const SizedBox(height: AppSpacing.xs),
              Text(context.tr('Your session has been reserved and confirmed.'),
                  style: AppTypography.caption),
              const SizedBox(height: AppSpacing.lg),

              // Receipt Ticket Card
              Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: AppSpacing.insetAllLg,
                  child: Column(
                    children: [
                      Text(booking.bookingNumber,
                          style: AppTypography.h3.copyWith(
                              fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                      const Divider(height: AppSpacing.lg),
                      _buildInfoRow('Coach', booking.coachName),
                      _buildInfoRow('Sport', booking.sportName),
                      _buildInfoRow(
                          'Session Type', booking.coachingType.displayName),
                      _buildInfoRow('Date', booking.date),
                      _buildInfoRow(
                          'Time', '${booking.startTime} – ${booking.endTime}'),
                      _buildInfoRow('Payment ID', booking.paymentId),
                      _buildInfoRow('Total Amount', priceStr, isBold: true),
                      const Divider(height: AppSpacing.lg),

                      // QR Code representation
                      Container(
                        padding: AppSpacing.insetAllMd,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Column(
                          children: [
                            const Icon(Icons.qr_code_2,
                                size: 120, color: Colors.black),
                            const SizedBox(height: 4),
                            Text(context.tr('Scan QR for session verification'),
                                style: AppTypography.caption
                                    .copyWith(color: Colors.black54)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Action Buttons
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () => context.go('/coach-bookings'),
                  child: Text(context.tr('View My Coach Bookings'),
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextButton(
                onPressed: () => context.go('/coaches'),
                child: Text(context.tr('Back to Coach Discovery')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary)),
          Text(value,
              style: TextStyle(
                fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
                color: isBold ? AppColors.primary : null,
              )),
        ],
      ),
    );
  }
}
