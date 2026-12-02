import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_empty_view.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_loading.dart';
import '../../domain/entities/booking_enums.dart';
import '../providers/booking_providers.dart';
import '../widgets/booking_card_widget.dart';

import '../../../../core/localization/app_localizations.dart';
class MyBookingsPage extends ConsumerWidget {
  const MyBookingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsAsync = ref.watch(myBookingsProvider);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.tr('My Bookings')),
          bottom: TabBar(
            tabs: [
              Tab(text: context.tr('Upcoming')),
              Tab(text: context.tr('Completed')),
              Tab(text: context.tr('Cancelled')),
            ],
          ),
        ),
        body: SafeArea(
          child: bookingsAsync.when(
            data: (bookings) {
              final upcoming = bookings
                  .where((b) => b.status == BookingStatus.confirmed)
                  .toList();
              final completed = bookings
                  .where((b) => b.status == BookingStatus.confirmed)
                  .toList(); // simulated
              final cancelled = bookings
                  .where((b) => b.status == BookingStatus.cancelled)
                  .toList();

              return TabBarView(
                children: [
                  _buildBookingsList(
                      context, upcoming, 'No upcoming bookings.'),
                  _buildBookingsList(
                      context, completed, 'No completed bookings.'),
                  _buildBookingsList(
                      context, cancelled, 'No cancelled bookings.'),
                ],
              );
            },
            loading: () =>
                AppLoading(message: context.tr('Loading your bookings...')),
            error: (err, _) => AppErrorView(message: err.toString()),
          ),
        ),
      ),
    );
  }

  Widget _buildBookingsList(
      BuildContext context, List<dynamic> list, String emptyMessage) {
    if (list.isEmpty) {
      return AppEmptyView(
        title: context.tr('No Bookings Found'),
        subtitle: emptyMessage,
        icon: Icons.bookmark_border_rounded,
      );
    }
    return ListView.separated(
      padding: AppSpacing.insetAllMd,
      itemCount: list.length,
      separatorBuilder: (_, __) => AppSpacing.gapSm,
      itemBuilder: (ctx, i) => BookingCardWidget(booking: list[i]),
    );
  }
}
