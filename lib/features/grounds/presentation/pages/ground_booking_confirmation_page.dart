import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/ground_booking_price_calculator.dart';
import '../../domain/entities/ground_booking.dart';

import '../../../../core/localization/app_localizations.dart';
class GroundBookingConfirmationPage extends StatelessWidget {
  final GroundBooking booking;

  const GroundBookingConfirmationPage({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    final priceText = GroundBookingPriceCalculator.formatPaiseToRupees(
        booking.totalAmountInPaise);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: context.tr('Back'),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/home');
            }
          },
        ),
        title: Text(context.tr('Booking Confirmation')),
        actions: [
          IconButton(
            icon: const Icon(Icons.home_rounded),
            tooltip: context.tr('Home'),
            onPressed: () => context.go('/home'),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: AppSpacing.insetAllLg,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Success Icon Header
              Container(
                width: 80,
                height: 80,
                decoration: const BoxDecoration(
                  color: AppColors.success,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, size: 48, color: Colors.white),
              ),
              const SizedBox(height: AppSpacing.md),

              Text(context.tr('BOOKING CONFIRMED'),
                  style:
                      AppTypography.h1.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: AppSpacing.xs),
              Text(
                context.tr('Your ground slot has been reserved successfully!'),
                style: AppTypography.bodySmall
                    .copyWith(color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.lg),

              // Confirmation Ticket Card
              Container(
                padding: AppSpacing.insetAllLg,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(context.tr('Booking ID'),
                        style: AppTypography.caption
                            .copyWith(color: AppColors.textSecondary)),
                    Text(
                      booking.bookingNumber,
                      style: AppTypography.h2.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // QR Code Placeholder
                    Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.qr_code_2,
                              size: 90, color: Colors.black),
                          Text(context.tr('Scan at Venue'),
                              style:
                                  AppTypography.caption.copyWith(fontSize: 10)),
                        ],
                      ),
                    ),
                    const Divider(height: AppSpacing.lg),

                    _buildInfoRow('Venue', booking.venueName),
                    _buildInfoRow('Court / Resource', booking.resourceName),
                    _buildInfoRow('Sport', booking.sportName),
                    _buildInfoRow('Date', booking.date),
                    _buildInfoRow('Time Slot',
                        '${booking.startTime} – ${booking.endTime}'),
                    _buildInfoRow('Total Paid', priceText),
                    _buildInfoRow('Status', booking.status.displayName,
                        valueColor: AppColors.success),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Action Buttons
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    context.go(AppRoutes.myGroundBookings);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text(context.tr('View My Ground Bookings')),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton(
                onPressed: () {
                  context.go(AppRoutes.home);
                },
                child: Text(context.tr('Back to Home')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: AppTypography.bodySmall
                  .copyWith(color: AppColors.textSecondary)),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: AppTypography.bodySmall.copyWith(
                fontWeight: FontWeight.bold,
                color: valueColor ?? AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
