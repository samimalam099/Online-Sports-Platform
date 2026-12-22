import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/widgets/player_avatar.dart';
import '../../../grounds/domain/entities/sports_venue.dart';
import '../../../grounds/presentation/providers/ground_providers.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/widgets/app_error_view.dart';
class GroundBookingsModal {
  static void show(BuildContext context, WidgetRef ref, SportsVenue venue) {
    var bookingsFuture = ref
        .read(groundRemoteDataSourceProvider)
        .fetchOwnerBookings(venue.id);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalCtx) => StatefulBuilder(
        builder: (stCtx, setSheetState) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(16),
        child: DraggableScrollableSheet(
          initialChildSize: 0.85,
          maxChildSize: 0.95,
          minChildSize: 0.5,
          expand: false,
          builder: (_, scrollCtrl) => SingleChildScrollView(
            controller: scrollCtrl,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.tr('{name} - Player Bookings', {'name': '${venue.name}'}),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            context.tr('Live list of players who booked slots'),
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(modalCtx),
                    ),
                  ],
                ),
                const Divider(),
                const SizedBox(height: 8),
                FutureBuilder(
                  future: bookingsFuture,
                  builder: (context,
                      AsyncSnapshot<List<Map<String, dynamic>>> snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(30.0),
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }
                    if (snapshot.hasError) {
                      return AppErrorView(
                        message: AppErrorView.friendlyMessage(snapshot.error!),
                        onRetry: () => setSheetState(() {
                          bookingsFuture = ref
                              .read(groundRemoteDataSourceProvider)
                              .fetchOwnerBookings(venue.id);
                        }),
                      );
                    }

                    final bookings = snapshot.data ?? [];

                    if (bookings.isEmpty) {
                      return Padding(
                        padding: EdgeInsets.all(24.0),
                        child: Center(
                          child:
                              Text(context.tr('No player bookings found for this ground.')),
                        ),
                      );
                    }

                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: bookings.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final bk = bookings[index];
                        final userMap = bk['user'] as Map?;
                        final playerName =
                            (userMap?['name'] ?? bk['userName'] ?? 'Player').toString();
                        final playerProfile = userMap?['playerProfile'] as Map?;
                        final playerAvatar = (playerProfile?['profileImage'] ??
                                userMap?['profileImage'] ??
                                userMap?['avatar'] ??
                                '')
                            .toString();
                        final playerContact =
                            userMap?['mobile'] ?? userMap?['email'] ?? 'N/A';
                        final bookingDate =
                            (bk['bookingDate'] ?? bk['createdAt'] ?? '')
                                .toString()
                                .split('T')
                                .first;
                        final startTime =
                            bk['startTime']?.toString() ?? '06:00';
                        final endTime = bk['endTime']?.toString() ?? '07:00';
                        final amount =
                            (bk['amount'] as num?)?.toDouble() ?? 500.0;
                        final status = bk['status']?.toString().toUpperCase() ??
                            'CONFIRMED';

                        return Card(
                          elevation: 1,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: Colors.grey.shade300),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        PlayerAvatar(
                                          name: playerName,
                                          imageUrl: playerAvatar,
                                          radius: 16,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          playerName,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: status == 'CANCELLED'
                                            ? Colors.red.shade100
                                            : Colors.green.shade100,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        status,
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: status == 'CANCELLED'
                                              ? Colors.red.shade900
                                              : Colors.green.shade900,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Icon(Icons.phone_outlined,
                                        size: 14, color: Colors.grey),
                                    const SizedBox(width: 4),
                                    Text(
                                      context.tr('Contact: {playerContact}', {'playerContact': '$playerContact'}),
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.calendar_month_outlined,
                                      size: 14,
                                      color: Colors.grey,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      context.tr('Date: {bookingDate}', {'bookingDate': '$bookingDate'}),
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    const SizedBox(width: 12),
                                    const Icon(
                                      Icons.access_time_rounded,
                                      size: 14,
                                      color: Colors.grey,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      context.tr('Slot: {startTime} - {endTime}', {'startTime': '$startTime', 'endTime': '$endTime'}),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      context.tr('Paid: ₹{toStringAsFixed}', {'toStringAsFixed': '${amount.toStringAsFixed(0)}'}),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primaryGreen,
                                        fontSize: 13,
                                      ),
                                    ),
                                    Text(
                                      'ID: ${bk['id'] ?? 'N/A'}',
                                      style: const TextStyle(
                                        fontSize: 10,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
}
