import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../academies/data/models/academy_model.dart';
import '../../../academies/presentation/providers/academy_providers.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/player_avatar.dart';
class AcademyBookingsModal {
  static void show(BuildContext context, WidgetRef ref, AcademyModel academy) {
    var membershipsFuture = ref
        .read(academyRemoteDataSourceProvider)
        .fetchAcademyMemberships(academy.id);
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
                            context.tr('{name} - Student Admissions', {'name': '${academy.name}'}),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            context.tr('Live list of students enrolled in academy batches'),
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
                  future: membershipsFuture,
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
                          membershipsFuture = ref
                              .read(academyRemoteDataSourceProvider)
                              .fetchAcademyMemberships(academy.id);
                        }),
                      );
                    }

                    final memberships = snapshot.data ?? [];

                    if (memberships.isEmpty) {
                      return Padding(
                        padding: EdgeInsets.all(24.0),
                        child: Center(
                          child: Text(
                            context.tr('No student admissions found for this academy.'),
                          ),
                        ),
                      );
                    }

                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: memberships.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final mb = memberships[index];
                        final playerObj = mb['player'] as Map?;
                        final userMap = playerObj?['user'] as Map?;
                        final studentName =
                            (userMap?['name'] ?? 'Student Player').toString();
                        final studentAvatar = (playerObj?['profileImage'] ??
                                userMap?['profileImage'] ??
                                userMap?['avatar'] ??
                                '')
                            .toString();
                        final studentContact =
                            userMap?['mobile'] ?? userMap?['email'] ?? 'N/A';
                        final sportName = (mb['sport'] as Map?)?['name'] ??
                            'Coaching Program';
                        final planName =
                            mb['planName']?.toString() ?? 'Standard Membership';
                        final fee = (mb['fee'] as num?)?.toDouble() ?? 0.0;
                        final startDate =
                            (mb['startDate'] ?? mb['joinedAt'] ?? '')
                                .toString()
                                .split('T')
                                .first;
                        final bookedOnDate =
                            (mb['joinedAt'] ?? mb['createdAt'] ?? startDate)
                                .toString()
                                .split('T')
                                .first;
                        final endDate =
                            mb['endDate']?.toString().split('T').first;
                        final status =
                            mb['status']?.toString().toUpperCase() ?? 'ACTIVE';

                        return Card(
                          elevation: 1,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: Colors.purple.shade200),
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
                                          name: studentName,
                                          imageUrl: studentAvatar,
                                          radius: 16,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          studentName,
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
                                        color: Colors.purple.shade100,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        status,
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.purple.shade900,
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
                                      context.tr('Contact: {studentContact}', {'studentContact': '$studentContact'}),
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.sports_cricket_outlined,
                                      size: 14,
                                      color: Colors.grey,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      context.tr('Sport & Plan: {sportName} ({planName})', {'sportName': '$sportName', 'planName': '$planName'}),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.calendar_month_outlined,
                                      size: 14,
                                      color: Colors.purple,
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        endDate != null && endDate.isNotEmpty
                                            ? 'For: $startDate to $endDate\nBooked on: $bookedOnDate'
                                            : 'For: $startDate\nBooked on: $bookedOnDate',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.purple,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      context.tr('Fee Paid: ₹{toStringAsFixed}', {'toStringAsFixed': fee.toStringAsFixed(0)}),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.purple,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Text(
                                        'ID: ${mb['id'] ?? 'N/A'}',
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: Colors.grey,
                                        ),
                                        overflow: TextOverflow.ellipsis,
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
