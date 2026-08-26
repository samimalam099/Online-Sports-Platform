import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/ground_booking_price_calculator.dart';
import '../../domain/entities/ground_booking.dart';
import '../../domain/entities/ground_enums.dart';
import '../providers/ground_providers.dart';

class GroundBookingDetailPage extends ConsumerWidget {
  final String bookingId;
  final GroundBooking? initialBooking;

  const GroundBookingDetailPage({
    super.key,
    required this.bookingId,
    this.initialBooking,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsAsync = ref.watch(myGroundBookingsProvider);
    final booking = initialBooking ??
        bookingsAsync.asData?.value.firstWhere(
          (b) => b.id == bookingId,
          orElse: () => throw Exception('Booking not found'),
        );

    if (booking == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Booking Details')),
        body: const Center(child: Text('Booking not found.')),
      );
    }

    final totalText = GroundBookingPriceCalculator.formatPaiseToRupees(
        booking.totalAmountInPaise);

    return Scaffold(
      appBar: AppBar(title: Text('Booking ${booking.bookingNumber}')),
      body: SingleChildScrollView(
        padding: AppSpacing.insetAllMd,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // QR Pass Header
            Container(
              padding: AppSpacing.insetAllLg,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(booking.bookingNumber,
                          style: AppTypography.h3
                              .copyWith(fontWeight: FontWeight.bold)),
                      Chip(
                        label: Text(booking.status.displayName),
                        backgroundColor:
                            booking.status == GroundBookingStatus.confirmed
                                ? AppColors.success.withOpacity(0.15)
                                : Colors.grey.shade200,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // QR Code Pass
                  Container(
                    width: 160,
                    height: 160,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.qr_code_2,
                            size: 110, color: Colors.black),
                        Text(booking.bookingNumber,
                            style: AppTypography.caption),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text('Show this QR code at venue entry',
                      style: AppTypography.caption
                          .copyWith(color: AppColors.textSecondary)),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Slot Details
            Text('Venue & Slot Information',
                style: AppTypography.h3.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: AppSpacing.xs),
            Card(
              child: Padding(
                padding: AppSpacing.insetAllMd,
                child: Column(
                  children: [
                    _buildRow('Venue Name', booking.venueName),
                    _buildRow('Court / Resource', booking.resourceName),
                    _buildRow('Sport', booking.sportName),
                    _buildRow('Booking Date', booking.date),
                    _buildRow('Slot Time',
                        '${booking.startTime} – ${booking.endTime}'),
                    _buildRow('Payment Order ID', booking.paymentId),
                    _buildRow('Total Paid', totalText, isBold: true),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Cancellation Policy Summary & Action
            if (booking.status == GroundBookingStatus.confirmed) ...[
              Text('Cancellation & Rescheduling',
                  style:
                      AppTypography.h3.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: AppSpacing.xs),
              Container(
                padding: AppSpacing.insetAllSm,
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.amber.shade200),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline,
                        color: Colors.amber, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Cancellation is available up to 12 hours before slot start time for an 80% refund.',
                        style: AppTypography.caption
                            .copyWith(color: Colors.brown.shade900),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text(
                                  'Reschedule window: Select a new slot from venue page.')),
                        );
                      },
                      child: const Text('Reschedule Slot'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _confirmCancel(context, ref, booking),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white),
                      child: const Text('Cancel Booking'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _confirmCancel(
      BuildContext context, WidgetRef ref, GroundBooking booking) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Ground Booking'),
        content: Text(
            'Cancel booking ${booking.bookingNumber}? Refund will be processed as per venue cancellation policy.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Back')),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              await ref.read(myGroundBookingsProvider.notifier).cancelBooking(
                  booking.id, 'User cancelled from details page');
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Booking cancelled successfully.')),
                );
              }
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('Confirm Cancel'),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: AppTypography.bodySmall
                  .copyWith(color: AppColors.textSecondary)),
          Text(
            value,
            style: AppTypography.bodySmall.copyWith(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
