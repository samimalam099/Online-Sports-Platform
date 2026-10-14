import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/ground_booking.dart';
import '../../domain/entities/ground_enums.dart';
import '../providers/ground_providers.dart';
import '../widgets/ground_booking_card.dart';

class MyGroundBookingsPage extends ConsumerWidget {
  const MyGroundBookingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsAsync = ref.watch(myGroundBookingsProvider);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            tooltip: 'Back',
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/home');
              }
            },
          ),
          title: const Text('My Ground Bookings'),
          actions: [
            IconButton(
              icon: const Icon(Icons.home_rounded),
              tooltip: 'Home',
              onPressed: () => context.go('/home'),
            ),
          ],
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
                .where((b) =>
                    b.status == GroundBookingStatus.confirmed ||
                    b.status == GroundBookingStatus.pending)
                .toList();
            final completed = bookings
                .where((b) => b.status == GroundBookingStatus.completed)
                .toList();
            final cancelled = bookings
                .where((b) =>
                    b.status == GroundBookingStatus.cancelled ||
                    b.status == GroundBookingStatus.expired)
                .toList();

            return TabBarView(
              children: [
                _buildBookingList(context, ref, upcoming,
                    emptyMessage: 'No upcoming ground bookings'),
                _buildBookingList(context, ref, completed,
                    emptyMessage: 'No completed ground bookings'),
                _buildBookingList(context, ref, cancelled,
                    emptyMessage: 'No cancelled ground bookings'),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, __) =>
              Center(child: Text('Error loading bookings: $err')),
        ),
      ),
    );
  }

  Widget _buildBookingList(
    BuildContext context,
    WidgetRef ref,
    List<GroundBooking> list, {
    required String emptyMessage,
  }) {
    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.event_busy,
                size: 64, color: AppColors.textSecondary),
            const SizedBox(height: AppSpacing.md),
            Text(emptyMessage,
                style:
                    AppTypography.h3.copyWith(color: AppColors.textSecondary)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: AppSpacing.insetAllMd,
      itemCount: list.length,
      itemBuilder: (context, index) {
        final booking = list[index];
        return GroundBookingCard(
          booking: booking,
          onTap: () {
            context.push('/ground-booking/${booking.id}', extra: booking);
          },
          onCancel: booking.status == GroundBookingStatus.confirmed
              ? () => _showCancelDialog(context, ref, booking)
              : null,
        );
      },
    );
  }

  void _showCancelDialog(
      BuildContext context, WidgetRef ref, GroundBooking booking) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Cancel Booking'),
          content: Text(
            'Are you sure you want to cancel booking ${booking.bookingNumber} at ${booking.venueName}?\n\nCancellation policy applies.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Keep Booking'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(ctx).pop();
                await ref
                    .read(myGroundBookingsProvider.notifier)
                    .cancelBooking(booking.id, 'User requested cancellation');
                ref.invalidate(multiDateResourceAvailabilityProvider);
                ref.invalidate(resourceAvailabilityProvider);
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
        );
      },
    );
  }
}
