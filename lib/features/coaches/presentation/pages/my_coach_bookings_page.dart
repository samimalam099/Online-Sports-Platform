import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/coach_enums.dart';
import '../providers/coach_providers.dart';
import '../widgets/coach_booking_card.dart';

class MyCoachBookingsPage extends ConsumerWidget {
  const MyCoachBookingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsAsync = ref.watch(myCoachBookingsProvider);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Coach Bookings'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Upcoming'),
              Tab(text: 'Completed'),
              Tab(text: 'Cancelled'),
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
          error: (err, __) => Center(child: Text('Error: $err')),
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
          onCancel: () async {
            final confirm = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Cancel Coach Booking'),
                content: const Text(
                    'Are you sure you want to cancel this booking? Cancellation policy applies.'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: const Text('Keep Booking'),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.error),
                    child: const Text('Confirm Cancel'),
                  ),
                ],
              ),
            );

            if (confirm == true) {
              final success = await ref
                  .read(myCoachBookingsProvider.notifier)
                  .cancelBooking(booking.id, 'User requested cancellation');

              if (context.mounted && success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Coach booking cancelled successfully.'),
                    backgroundColor: AppColors.error,
                  ),
                );
              }
            }
          },
        );
      },
    );
  }
}
