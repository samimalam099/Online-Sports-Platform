import 'package:flutter/material.dart';
import '../../../../core/widgets/app_error_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/coach_enums.dart';
import '../providers/coach_providers.dart';
import '../widgets/coach_booking_card.dart';
import '../../../policies/presentation/widgets/cancellation_quote_modal.dart';

import '../../../../core/localization/app_localizations.dart';
class MyCoachBookingsPage extends ConsumerWidget {
  const MyCoachBookingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsAsync = ref.watch(myCoachBookingsProvider);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.tr('My Coach Bookings')),
          bottom: TabBar(
            tabs: [
              Tab(text: context.tr('Upcoming')),
              Tab(text: context.tr('Completed')),
              Tab(text: context.tr('Cancelled')),
            ],
          ),
        ),
        body: bookingsAsync.when(
          data: (bookings) {
            final upcoming = bookings
                .where((b) => b.status == CoachBookingStatus.confirmed)
                .toList();
            final completed = bookings
                .where((b) => b.status == CoachBookingStatus.completed)
                .toList();
            final cancelled = bookings
                .where((b) => b.status == CoachBookingStatus.cancelled)
                .toList();

            return TabBarView(
              children: [
                _buildBookingList(
                    context, ref, upcoming, 'No upcoming coach bookings'),
                _buildBookingList(
                    context, ref, completed, 'No completed coach sessions'),
                _buildBookingList(
                    context, ref, cancelled, 'No cancelled coach bookings'),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, __) => AppErrorView(message: AppErrorView.friendlyMessage(err)),
        ),
      ),
    );
  }

  Widget _buildBookingList(BuildContext context, WidgetRef ref,
      List<dynamic> list, String emptyMessage) {
    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.bookmark_outline,
                size: 64, color: AppColors.textSecondary),
            const SizedBox(height: AppSpacing.md),
            Text(emptyMessage, style: AppTypography.h3),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: AppSpacing.insetAllMd,
      itemCount: list.length,
      itemBuilder: (context, index) {
        final booking = list[index];
        return CoachBookingCard(
          booking: booking,
          onCancel: () {
            CancellationQuoteModal.show(
              context,
              bookingId: booking.id,
              onCancelledSuccess: () {
                ref.invalidate(myCoachBookingsProvider);
              },
            );
          },
        );
      },
    );
  }
}
