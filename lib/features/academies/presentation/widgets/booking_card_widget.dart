import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/admission_price_calculator.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/academy_booking.dart';
import '../../domain/entities/booking_enums.dart';
import '../providers/booking_providers.dart';
import '../../../notifications/presentation/providers/notification_providers.dart';
import '../../../payments/presentation/providers/payment_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class BookingCardWidget extends ConsumerWidget {
  final AcademyBooking booking;

  const BookingCardWidget({
    super.key,
    required this.booking,
  });

  Color _getStatusColor(BookingStatus status) {
    switch (status) {
      case BookingStatus.confirmed:
        return AppColors.success;
      case BookingStatus.cancelled:
      case BookingStatus.rejected:
      case BookingStatus.expired:
        return AppColors.error;
      default:
        return AppColors.warning;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isCancelled = booking.status == BookingStatus.cancelled;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  booking.academyName,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _getStatusColor(booking.status).withAlpha(30),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  booking.status.name.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: _getStatusColor(booking.status),
                  ),
                ),
              ),
            ],
          ),
          AppSpacing.gapXs,
          Text(
            '${booking.sportName} • ${booking.batchName}',
            style: theme.textTheme.bodyMedium,
          ),
          AppSpacing.gapSm,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.tr('Amount Paid: {totalAmountInPaise}', {'totalAmountInPaise': '${AdmissionPriceCalculator.formatPaiseToRupees(booking.totalAmountInPaise)}'}),
                style: theme.textTheme.titleSmall?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (!isCancelled && booking.status == BookingStatus.confirmed)
                TextButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: Text(ctx.tr('Cancel Booking')),
                        content: Text(
                          ctx.tr('Are you sure you want to cancel this booking? Refunds will be processed per the academy policy.'),
                        ),
                        actions: [
                          TextButton(
                            child: Text(ctx.tr('No')),
                            onPressed: () => Navigator.of(ctx).pop(),
                          ),
                          TextButton(
                            child: Text(ctx.tr('Yes, Cancel'),
                                style: TextStyle(color: AppColors.error)),
                            onPressed: () async {
                              Navigator.of(ctx).pop();
                              await ref
                                  .read(academyBookingRepositoryProvider)
                                  .cancelBooking(
                                      bookingId: booking.id,
                                      reason: 'User requested');
                              ref.invalidate(myBookingsProvider);
                              ref.invalidate(userWalletProvider);
                              ref.invalidate(walletTransactionsProvider);
                              ref.invalidate(notificationsListProvider);
                              ref.invalidate(unreadNotificationCountProvider);
                            },
                          ),
                        ],
                      ),
                    );
                  },
                  child: Text(context.tr('Cancel'),
                      style: TextStyle(color: AppColors.error)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
