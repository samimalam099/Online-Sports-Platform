import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/widgets/app_month_strip.dart';

import '../../../../core/localization/app_localizations.dart';
class AcademyPracticeSlotsWidget extends ConsumerStatefulWidget {
  final String academyId;
  final double baseMonthlyFee;
  final bool isOwnerView;

  const AcademyPracticeSlotsWidget({
    super.key,
    required this.academyId,
    this.baseMonthlyFee = 2500,
    this.isOwnerView = false,
  });

  @override
  ConsumerState<AcademyPracticeSlotsWidget> createState() =>
      _AcademyPracticeSlotsWidgetState();
}

class _AcademyPracticeSlotsWidgetState
    extends ConsumerState<AcademyPracticeSlotsWidget> {
  Set<String> _selectedMonths = {};
  final Set<String> _selectedSlotIds = {'slot_101'};

  final List<Map<String, dynamic>> _mockPracticeSlots = [
    {
      'id': 'slot_101',
      'time': '06:00 AM - 08:00 AM',
      'label': 'Morning Practice Batch',
      'status': 'available',
    },
    {
      'id': 'slot_102',
      'time': '08:00 AM - 10:00 AM',
      'label': 'Morning Pro Batch',
      'status': 'available',
    },
    {
      'id': 'slot_103',
      'time': '10:00 AM - 12:00 PM',
      'label': 'Midday Drills',
      'status': 'available',
    },
    {
      'id': 'slot_104',
      'time': '04:00 PM - 06:00 PM',
      'label': 'Evening Beginner',
      'status': 'available',
    },
    {
      'id': 'slot_105',
      'time': '06:00 PM - 08:00 PM',
      'label': 'Night Practice Batch',
      'status': 'available',
    },
    {
      'id': 'slot_106',
      'time': '08:00 PM - 10:00 PM',
      'label': 'Late Night League',
      'status': 'available',
    },
  ];

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final monthsCount = _selectedMonths.isEmpty ? 1 : _selectedMonths.length;
    final slotsCount = _selectedSlotIds.isEmpty ? 1 : _selectedSlotIds.length;
    final grossTotal = (widget.baseMonthlyFee * monthsCount * slotsCount).toInt();
    final netTotal = grossTotal;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Select Month (1 Month to 1 Year Extended Enrollment)
        AppMonthStrip(
          selectedMonths: _selectedMonths,
          onMonthsChanged: (months) {
            setState(() => _selectedMonths = months);
          },
        ),
        const SizedBox(height: 20),

        // 2. Available Practice Slots Header & Legend
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.tr('Available Practice Slots'),
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.clip,
                      style: AppTypography.h3
                          .copyWith(fontWeight: FontWeight.bold)),
                  if (_selectedSlotIds.isNotEmpty)
                    Text(
                      context.tr('Practice timing selected'),
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.clip,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2563EB),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (widget.isOwnerView) ...[
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () => _showEditAcademySlotDialog(),
                icon: const Icon(Icons.edit_rounded, size: 14),
                label: Text(context.tr('Edit Timing & Fee'), style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 6),
            ],
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                _buildLegendItem(const Color(0xFF2563EB), 'Selected'),
                _buildLegendItem(Colors.grey.shade400, 'Available'),
                _buildLegendItem(const Color(0xFFEF4444), 'Booked'),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),

        // 3. Practice Slots Grid (Green Border Available, Electric Blue Selected, Red Booked)
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            childAspectRatio: 1.9,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
          ),
          itemCount: _mockPracticeSlots.length,
          itemBuilder: (context, index) {
            final slot = _mockPracticeSlots[index];
            final isSelected = _selectedSlotIds.contains(slot['id']);
            final isBooked = slot['status'] == 'booked';

            Color bgColor;
            Color borderColor;
            Color textColor;
            Color subTextColor;

            if (isSelected) {
              bgColor = const Color(0xFF2563EB); // Electric Blue
              borderColor = const Color(0xFF2563EB);
              textColor = Colors.white;
              subTextColor = Colors.white.withAlpha(220);
            } else if (!isBooked) {
              bgColor = theme.cardTheme.color ?? Colors.white;
              borderColor = const Color(0xFF22C55E); // Green border for Available
              textColor = isDark ? Colors.white : AppColors.textPrimary;
              subTextColor = AppColors.textSecondary;
            } else {
              bgColor = const Color(0xFFEF4444); // Red fill for Booked
              borderColor = const Color(0xFFEF4444);
              textColor = Colors.white;
              subTextColor = Colors.white.withAlpha(220);
            }

            return InkWell(
              onTap: () {
                if (widget.isOwnerView) {
                  if (!isBooked) {
                    _showEditAcademySlotDialog(slot);
                    return;
                  }
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Row(
                        children: [
                          Icon(
                            isBooked ? Icons.person_pin_rounded : Icons.event_available_rounded,
                            color: isBooked ? Colors.red : Colors.green,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              slot['label'].toString(),
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isBooked ? ctx.tr('Player Booking Details:') : ctx.tr('Slot Availability:'),
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                          const SizedBox(height: 8),
                          Text('• Timing: ${slot['time']}'),
                          Text(isBooked ? ctx.tr('• Status: BOOKED / FULL 🔴') : ctx.tr('• Status: AVAILABLE FOR PLAYER BOOKING 🟢')),
                          if (isBooked) ...[
                            const SizedBox(height: 4),
                            Text('• Student: ${(slot['studentName'] ?? 'Enrolled Member')}'),
                            Text(ctx.tr('• Plan: Active Monthly Practice Membership')),
                          ] else ...[
                            const SizedBox(height: 4),
                            Text('• Fee: ₹${((slot['fee'] as num?)?.toInt() ?? widget.baseMonthlyFee.toInt())} / month'),
                            Text(ctx.tr('• Note: Players can join this practice batch online.')),
                          ],
                        ],
                      ),
                      actions: [
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () {
                            Navigator.pop(ctx);
                            _showEditAcademySlotDialog(slot);
                          },
                          icon: const Icon(Icons.edit_rounded, size: 14),
                          label: Text(ctx.tr('Edit This Slot & Fee'), style: TextStyle(fontSize: 12)),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: Text(ctx.tr('Close')),
                        ),
                      ],
                    ),
                  );
                } else if (!isBooked) {
                  setState(() {
                    final id = slot['id'].toString();
                    if (_selectedSlotIds.contains(id)) {
                      if (_selectedSlotIds.length > 1) {
                        _selectedSlotIds.remove(id);
                      }
                    } else {
                      _selectedSlotIds.add(id);
                    }
                  });
                }
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: borderColor, width: 1.5),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      slot['time'].toString().replaceAll(' - ', '\n'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      isBooked
                          ? context.tr('BOOKED')
                          : '₹${((slot['fee'] as num?)?.toInt() ?? widget.baseMonthlyFee.toInt())}/mo',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight:
                            isBooked ? FontWeight.w900 : FontWeight.bold,
                        color: subTextColor,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 16),

        // 4. Enroll Action Summary / Owner Read-Only Banner
        if (widget.isOwnerView)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.purple.withAlpha(20),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.purple.withAlpha(40), width: 1),
            ),
            child: Row(
              children: [
                Icon(Icons.shield_outlined, color: Colors.purple, size: 20),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    context.tr('Owner View: Tap any slot to inspect player bookings. Booking actions are disabled for owners.'),
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.purple,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary.withAlpha(15),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.primary.withAlpha(40), width: 1),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$monthsCount Month(s) × $slotsCount Slot(s)',
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.clip,
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Total Fee: ₹$netTotal',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () {
                    final selectedSlots = _mockPracticeSlots
                        .where((s) => _selectedSlotIds.contains(s['id']))
                        .toList();
                    if (selectedSlots.isEmpty) {
                      selectedSlots.add(_mockPracticeSlots.first);
                    }
                    final combinedTime = selectedSlots
                        .map((s) => s['time']?.toString() ?? '')
                        .where((t) => t.isNotEmpty)
                        .join(', ');
                    final combinedLabel = selectedSlots
                        .map((s) => s['label']?.toString() ?? '')
                        .where((l) => l.isNotEmpty)
                        .join(', ');
                    final sortedMonths = _selectedMonths.toList()..sort();
                    context.push(
                      '/academies/${widget.academyId}/join',
                      extra: {
                        'monthsCount': monthsCount,
                        'slotsCount': slotsCount,
                        'selectedMonths': sortedMonths,
                        'slotId': selectedSlots.first['id'],
                        'slotIds': selectedSlots.map((s) => s['id']).toList(),
                        'slotTime': combinedTime.isNotEmpty
                            ? combinedTime
                            : '06:00 AM - 08:00 AM',
                        'slotLabel': combinedLabel.isNotEmpty
                            ? combinedLabel
                            : 'Practice Session',
                        'fee': netTotal.toDouble(),
                        'baseMonthlyFee': effectiveMonthlyFee,
                      },
                    );
                  },
                  icon: const Icon(Icons.school_rounded, size: 16),
                  label: Text(context.tr('Join Academy'),
                      style:
                          TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
      ],
    );
  }

  double? _customMonthlyFee;
  double get effectiveMonthlyFee => _customMonthlyFee ?? widget.baseMonthlyFee;

  void _showEditAcademySlotDialog([Map<String, dynamic>? slot]) {
    final titleCtrl = TextEditingController(text: slot?['label']?.toString() ?? 'Practice Batch');
    final timeCtrl = TextEditingController(text: slot?['time']?.toString() ?? '06:00 AM - 08:00 AM');
    final currentSlotFee = (slot?['fee'] as num?)?.toDouble() ?? effectiveMonthlyFee;
    final feeCtrl = TextEditingController(text: currentSlotFee.toStringAsFixed(0));

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              const Icon(Icons.edit_calendar_rounded, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  slot != null ? 'Edit ${slot['label']}' : context.tr('Edit Practice Slots & Fee'),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr('Modify practice session timing and monthly membership fee:'),
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: titleCtrl,
                decoration: InputDecoration(
                  labelText: context.tr('Batch / Slot Name'),
                  hintText: context.tr('Morning Practice Batch'),
                  prefixIcon: Icon(Icons.label_outline_rounded, size: 18),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: timeCtrl,
                decoration: InputDecoration(
                  labelText: context.tr('Slot Timing'),
                  hintText: context.tr('06:00 AM - 08:00 AM'),
                  prefixIcon: Icon(Icons.access_time_rounded, size: 18),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: feeCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: context.tr('Monthly Fee (₹/month)'),
                  hintText: '2500',
                  prefixIcon: Icon(Icons.currency_rupee_rounded, size: 18),
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: Text(context.tr('Cancel')),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                final newTitle = titleCtrl.text.trim();
                final newTime = timeCtrl.text.trim();
                final newFee = double.tryParse(feeCtrl.text.trim()) ?? currentSlotFee;

                setState(() {
                  if (slot != null) {
                    slot['label'] = newTitle;
                    slot['time'] = newTime;
                    slot['fee'] = newFee;
                  } else {
                    _customMonthlyFee = newFee;
                    for (var s in _mockPracticeSlots) {
                      s['fee'] = newFee;
                    }
                  }
                });

                try {
                  final apiClient = ref.read(apiClientProvider);
                  await apiClient.patch('/academies/${widget.academyId}', data: {
                    'openingTime': newTime.split(' - ').first,
                    'closingTime': newTime.contains(' - ') ? newTime.split(' - ').last : newTime,
                  });
                } catch (_) {}

                if (!context.mounted) return;
                final messenger = ScaffoldMessenger.of(context);
                if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(context.tr('Academy practice slots & monthly fee updated successfully!')),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              icon: const Icon(Icons.save_rounded, size: 16),
              label: Text(context.tr('Save Changes')),
            ),
          ],
        ),
      ),
    );
  }
}
