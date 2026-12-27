import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../grounds/domain/entities/ground_enums.dart';
import '../../../grounds/domain/entities/sports_venue.dart';
import '../../../grounds/domain/entities/time_slot.dart';
import '../../../grounds/presentation/providers/ground_providers.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/widgets/app_error_view.dart';
class GroundSlotsModal {
  static final Map<String, TimeSlot> _groundSlotOverrides = {};
  static final Map<String, double> _groundBasePriceOverrides = {};

  static int _toMinutes(String hhmm) {
    final parts = hhmm.trim().split(':');
    final h = parts.isNotEmpty ? (int.tryParse(parts[0]) ?? 0) : 0;
    final m = parts.length > 1 ? (int.tryParse(parts[1].split(' ').first) ?? 0) : 0;
    return h * 60 + m;
  }

  static void show(BuildContext context, WidgetRef ref, SportsVenue venue) {
    String selectedDateStr = DateTime.now().toString().split(' ').first;
    final remoteDs = ref.read(groundRemoteDataSourceProvider);
    Future<dynamic> availabilityFuture = remoteDs.getAvailability(
      resourceId: venue.id,
      date: selectedDateStr,
    );
    Future<List<Map<String, dynamic>>> ownerBookingsFuture =
        remoteDs.fetchOwnerBookings(venue.id);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalCtx) => StatefulBuilder(
        builder: (stCtx, setSheetState) {

          return Container(
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(20)),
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
                          child: Text(
                            context.tr('{name} - Slot Availability Inspector', {'name': '${venue.name}'}),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(modalCtx),
                        ),
                      ],
                    ),
                    const Divider(),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withAlpha(20),
                        borderRadius: BorderRadius.circular(10),
                        border:
                            Border.all(color: AppColors.primary.withAlpha(40)),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.shield_outlined,
                            size: 18,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              context.tr('Owner View: Inspect live player bookings or modify slot prices.'),
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: () => showEditGroundSlotPricingDialog(
                              context,
                              ref,
                              venue,
                              setSheetState,
                            ),
                            icon: const Icon(Icons.edit_rounded, size: 14),
                            label: Text(
                              context.tr('Edit Timing & Price'),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Date selector
                    Text(
                      context.tr('Select Date:'),
                      style:
                          TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: List.generate(7, (idx) {
                          final date = DateTime.now().add(Duration(days: idx));
                          final dStr = date.toString().split(' ').first;
                          final isSel = dStr == selectedDateStr;
                          final label = idx == 0
                              ? 'Today'
                              : idx == 1
                                  ? 'Tomorrow'
                                  : '${date.day}/${date.month}';
                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              label: Text(
                                label,
                                style: const TextStyle(fontSize: 11),
                              ),
                              selected: isSel,
                              selectedColor: AppColors.primary,
                              labelStyle: TextStyle(
                                color: isSel ? Colors.white : Colors.black87,
                                fontWeight: FontWeight.bold,
                              ),
                              onSelected: (sel) {
                                if (sel) {
                                  setSheetState(() {
                                    selectedDateStr = dStr;
                                    availabilityFuture =
                                        remoteDs.getAvailability(
                                      resourceId: venue.id,
                                      date: selectedDateStr,
                                    );
                                  });
                                }
                              },
                            ),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Live slot status from backend
                    FutureBuilder(
                      future: Future.wait([
                        availabilityFuture,
                        ownerBookingsFuture,
                      ]),
                      builder:
                          (context, AsyncSnapshot<List<dynamic>> snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(30.0),
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }
                        if (snapshot.hasError) {
                          return AppErrorView(
                            message:
                                AppErrorView.friendlyMessage(snapshot.error!),
                            onRetry: () => setSheetState(() {
                              availabilityFuture = remoteDs.getAvailability(
                                resourceId: venue.id,
                                date: selectedDateStr,
                              );
                              ownerBookingsFuture =
                                  remoteDs.fetchOwnerBookings(venue.id);
                            }),
                          );
                        }

                        final slots =
                            (snapshot.data?[0] as List<TimeSlot>?) ?? [];
                        final rawBookings = (snapshot.data?[1]
                                as List<Map<String, dynamic>>?) ??
                            [];

                        if (slots.isEmpty) {
                          return Padding(
                            padding: EdgeInsets.all(20.0),
                            child: Text(
                              context.tr('No slot data available for selected date.'),
                            ),
                          );
                        }

                        final activeBookings = rawBookings.where((b) {
                          final s = (b['status'] ?? '').toString().toUpperCase();
                          return s != 'CANCELLED' && s != 'REJECTED';
                        }).toList();
                        final bookedDateCounts = <String, int>{};
                        for (final b in activeBookings) {
                          final d = (b['bookingDate'] ?? b['date'] ?? b['createdAt'] ?? '')
                              .toString()
                              .split('T')
                              .first;
                          if (d.isNotEmpty) {
                            bookedDateCounts[d] = (bookedDateCounts[d] ?? 0) + 1;
                          }
                        }
                        final bookedDatesList = bookedDateCounts.keys.toList()..sort();

                        int isSlotBookedCount = 0;
                        final slotMatches = slots.map((rawSlot) {
                          final sStart = _toMinutes(rawSlot.startTime);
                          final sEnd = _toMinutes(rawSlot.endTime);
                          final match = activeBookings.firstWhere(
                            (b) {
                              final bDate = (b['bookingDate'] ??
                                      b['date'] ??
                                      b['createdAt'] ??
                                      '')
                                  .toString()
                                  .split('T')
                                  .first;
                              if (bDate != selectedDateStr) return false;
                              final bStart = _toMinutes(b['startTime']?.toString() ?? '');
                              final bEnd = _toMinutes(b['endTime']?.toString() ?? '');
                              if (bEnd > bStart) {
                                return bStart < sEnd && bEnd > sStart;
                              }
                              return bStart == sStart;
                            },
                            orElse: () => <String, dynamic>{},
                          );
                          final booked = rawSlot.isBooked ||
                              rawSlot.status == SlotStatus.booked ||
                              match.isNotEmpty;
                          if (booked) isSlotBookedCount++;
                          return match;
                        }).toList();
                        final availableCount = slots.length - isSlotBookedCount;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (bookedDatesList.isNotEmpty) ...[
                              Text(
                                context.tr('Booked Dates (tap to view):'),
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.red,
                                ),
                              ),
                              const SizedBox(height: 6),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: bookedDatesList.map((d) {
                                    final isSel = d == selectedDateStr;
                                    final cnt = bookedDateCounts[d] ?? 1;
                                    return Padding(
                                      padding: const EdgeInsets.only(right: 6),
                                      child: ActionChip(
                                        avatar: Icon(
                                          Icons.event_busy_rounded,
                                          size: 14,
                                          color: isSel ? Colors.white : Colors.red.shade700,
                                        ),
                                        label: Text(
                                          '$d ($cnt)',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: isSel ? Colors.white : Colors.red.shade800,
                                          ),
                                        ),
                                        backgroundColor: isSel
                                            ? Colors.red.shade700
                                            : Colors.red.shade50,
                                        onPressed: () {
                                          setSheetState(() {
                                            selectedDateStr = d;
                                            availabilityFuture = remoteDs.getAvailability(
                                              resourceId: venue.id,
                                              date: selectedDateStr,
                                            );
                                          });
                                        },
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  context.tr('Time Slots ({length})', {'length': '${slots.length}'}),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Row(
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: const BoxDecoration(
                                        color: Colors.green,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '$availableCount Available',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Colors.green,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: Colors.red.shade700,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '$isSlotBookedCount Booked',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.red.shade700,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: slots.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (context, index) {
                                final rawSlot = slots[index];
                                final matchedBooking = slotMatches[index];

                                final hasMatchingBooking =
                                    matchedBooking.isNotEmpty;
                                final isBooked = rawSlot.isBooked ||
                                    rawSlot.status == SlotStatus.booked ||
                                    hasMatchingBooking;
                                final bookingUser = hasMatchingBooking
                                    ? matchedBooking['user'] as Map?
                                    : null;
                                final playerName = bookingUser?['name'] ??
                                    (hasMatchingBooking
                                        ? matchedBooking['userName']
                                        : null);
                                final playerPhone = bookingUser?['mobile'] ??
                                    bookingUser?['phone'];

                                final venueBasePrice =
                                    _groundBasePriceOverrides[venue.id];
                                final overriddenSlot = _groundSlotOverrides[
                                        '${venue.id}_${rawSlot.id}'] ??
                                    _groundSlotOverrides[
                                        '${venue.id}_${rawSlot.startTime}_${rawSlot.endTime}'] ??
                                    _groundSlotOverrides[rawSlot.id] ??
                                    _groundSlotOverrides[
                                        '${rawSlot.startTime}_${rawSlot.endTime}'];
                                final slotPrice = overriddenSlot != null
                                    ? overriddenSlot.priceInPaise / 100
                                    : (venueBasePrice ??
                                        (rawSlot.priceInPaise > 0
                                            ? rawSlot.priceInPaise / 100
                                            : venue.startingPriceInPaise /
                                                100));

                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isBooked
                                        ? Colors.red.shade50
                                        : Colors.green.shade50,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: isBooked
                                          ? Colors.red.shade200
                                          : Colors.green.shade200,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(
                                            isBooked
                                                ? Icons.lock_rounded
                                                : Icons
                                                    .check_circle_outline_rounded,
                                            size: 18,
                                            color: isBooked
                                                ? Colors.red.shade700
                                                : Colors.green.shade700,
                                          ),
                                          const SizedBox(width: 10),
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                '${rawSlot.startTime} - ${rawSlot.endTime}',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 13,
                                                  color: isBooked
                                                      ? Colors.red.shade900
                                                      : Colors.green.shade900,
                                                ),
                                              ),
                                              if (isBooked &&
                                                  playerName != null)
                                                Text(
                                                  'Booked by: $playerName ${playerPhone != null ? "($playerPhone)" : ""}',
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    color: Colors.red.shade700,
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ],
                                      ),
                                      Row(
                                        children: [
                                          Text(
                                            '₹${slotPrice.toStringAsFixed(0)}',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                              color: isBooked
                                                  ? Colors.red.shade900
                                                  : AppColors.primary,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          InkWell(
                                            onTap: () =>
                                                showEditGroundSlotPricingDialog(
                                              context,
                                              ref,
                                              venue,
                                              setSheetState,
                                              targetSlot: rawSlot,
                                            ),
                                            child: Container(
                                              padding: const EdgeInsets.all(4),
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                                border: Border.all(
                                                  color: Colors.grey.shade300,
                                                ),
                                              ),
                                              child: const Icon(
                                                Icons.edit_rounded,
                                                size: 14,
                                                color: AppColors.primary,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  static void showEditGroundSlotPricingDialog(
    BuildContext context,
    WidgetRef ref,
    SportsVenue venue,
    void Function(void Function()) parentSetState, {
    TimeSlot? targetSlot,
  }) {
    final defaultPrice = targetSlot != null
        ? targetSlot.priceInPaise / 100
        : venue.startingPriceInPaise / 100;
    final priceCtrl = TextEditingController(
      text: defaultPrice > 0 ? defaultPrice.toStringAsFixed(0) : '600',
    );
    final startTimeCtrl = TextEditingController(
      text: targetSlot != null ? targetSlot.startTime : '06:00',
    );
    final endTimeCtrl = TextEditingController(
      text: targetSlot != null ? targetSlot.endTime : '07:00',
    );

    showDialog(
      context: context,
      builder: (dlgCtx) => StatefulBuilder(
        builder: (dialogContext, setDlgState) {
          return AlertDialog(
            title: Row(
              children: [
                const Icon(Icons.price_change_rounded,
                    color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    targetSlot != null
                        ? 'Edit Slot Pricing & Time'
                        : 'Set Ground Hourly Rate',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Venue: ${venue.name}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (targetSlot != null) ...[
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: startTimeCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Start Time',
                              hintText: 'HH:MM (e.g. 06:00)',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: endTimeCtrl,
                            decoration: const InputDecoration(
                              labelText: 'End Time',
                              hintText: 'HH:MM (e.g. 07:00)',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextField(
                    controller: priceCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: targetSlot != null
                          ? 'Slot Price (₹)'
                          : 'Default Hourly Rate (₹)',
                      hintText: 'e.g. 800',
                      prefixText: '₹ ',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dlgCtx),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                onPressed: () async {
                  final newPrice = double.tryParse(priceCtrl.text.trim()) ?? 0;
                  if (newPrice <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please enter a valid price amount'),
                      ),
                    );
                    return;
                  }

                  try {
                    final remoteDs = ref.read(groundRemoteDataSourceProvider);
                    await remoteDs.updateGround(venue.id, {
                      if (targetSlot == null)
                        'openingTime': startTimeCtrl.text.trim(),
                      if (targetSlot == null)
                        'closingTime': endTimeCtrl.text.trim(),
                      'pricePerHour': newPrice,
                      'startingPriceInPaise': (newPrice * 100).toInt(),
                    });

                    parentSetState(() {
                      if (targetSlot != null) {
                        final updatedSlot = targetSlot.copyWith(
                          priceInPaise: (newPrice * 100).round(),
                          startTime: startTimeCtrl.text.trim(),
                          endTime: endTimeCtrl.text.trim(),
                        );
                        final origKey =
                            '${targetSlot.startTime}_${targetSlot.endTime}';
                        final newKey =
                            '${startTimeCtrl.text.trim()}_${endTimeCtrl.text.trim()}';
                        _groundSlotOverrides['${venue.id}_${targetSlot.id}'] =
                            updatedSlot;
                        _groundSlotOverrides[targetSlot.id] = updatedSlot;
                        _groundSlotOverrides['${venue.id}_$origKey'] =
                            updatedSlot;
                        _groundSlotOverrides['${venue.id}_$newKey'] =
                            updatedSlot;
                        _groundSlotOverrides[origKey] = updatedSlot;
                        _groundSlotOverrides[newKey] = updatedSlot;
                      }
                      _groundBasePriceOverrides[venue.id] = newPrice;
                    });

                    if (dlgCtx.mounted) Navigator.pop(dlgCtx);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Updated ${venue.name} pricing to ₹${newPrice.toStringAsFixed(0)}/hr successfully!',
                          ),
                          backgroundColor: AppColors.primaryGreen,
                        ),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Pricing update failed: $e'),
                          backgroundColor: AppColors.error,
                        ),
                      );
                    }
                  }
                },
                child: const Text('Save Pricing'),
              ),
            ],
          );
        },
      ),
    );
  }
}
