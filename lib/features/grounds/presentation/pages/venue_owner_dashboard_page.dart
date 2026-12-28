import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/navigation_utils.dart';
import '../../domain/entities/venue_slot.dart';
import '../providers/venue_management_providers.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../../partner_dashboards/presentation/providers/business_owner_providers.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/widgets/export_excel_sheet.dart';
class VenueOwnerDashboardPage extends ConsumerWidget {
  const VenueOwnerDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final ownerId = user?.id ?? '';
    final myGroundsAsync = ref.watch(myGroundsProvider);
    final myVenues = myGroundsAsync.valueOrNull ?? [];
    final venueId = myVenues.isNotEmpty ? myVenues.first.id : '';


    final profileAsync = ref.watch(venueOwnerProfileProvider(ownerId));
    final selectedDate = ref.watch(venueSelectedDateProvider);
    final slotsAsync = ref.watch(venueSlotsControllerProvider(venueId));

    return Scaffold(
      appBar: AppBar(
        leading:
            const AppBackButton(fallbackRoute: AppRoutes.workspaceSelection),
        title: Text(context.tr('Ground Owner & Turf Hub')),
        actions: [
          IconButton(
            icon: const Icon(Icons.table_chart_outlined),
            tooltip: context.tr('Export Excel'),
            onPressed: () => ExcelExportSheet.show(
              context,
              role: ExportDashboardRole.groundOwner,
              grounds: myVenues
                  .map((v) => ExportEntityOption(id: v.id, label: v.name))
                  .toList(),
              initialGroundId: venueId.isNotEmpty ? venueId : null,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.swap_horiz_rounded),
            tooltip: context.tr('Switch Workspace'),
            onPressed: () => context.push(AppRoutes.workspaceSelection),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.insetAllMd,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Venue / Owner Summary Card
            profileAsync.when(
              data: (profile) => Card(
                elevation: 1,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: AppSpacing.insetAllMd,
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withAlpha(25),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.stadium_rounded,
                            color: AppColors.primary, size: 28),
                      ),
                      AppSpacing.gapMd,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(profile.businessName, style: AppTypography.h3),
                            const SizedBox(height: 2),
                            Text(context.tr('Contact: {contact}', {'contact': '${profile.contact}'}),
                                style: AppTypography.caption),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.green.withAlpha(20),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: Colors.green.withAlpha(60)),
                        ),
                        child: Text(
                          context.tr('VERIFIED'),
                          style: TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              loading: () => const LinearProgressIndicator(),
              error: (err, _) => Text(context.tr('Error loading owner profile: {err}', {'err': '$err'})),
            ),
            AppSpacing.gapMd,

            // Date Selector Bar
            _buildDateSelector(context, ref, selectedDate),
            AppSpacing.gapMd,

            // Slots State & KPIs
            slotsAsync.when(
              data: (slots) {
                final total = slots.length;
                final available = slots
                    .where((s) => s.status == SlotStatus.available)
                    .length;
                final bookedOnline =
                    slots.where((s) => s.status == SlotStatus.booked).length;
                final blockedOrWalkIn =
                    slots.where((s) => s.status == SlotStatus.blocked).length;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Fast Operations Metrics
                    Row(
                      children: [
                        _buildMetricChip(
                            label: context.tr('Available'),
                            count: '$available',
                            color: Colors.green),
                        const SizedBox(width: 8),
                        _buildMetricChip(
                            label: context.tr('Online Paid'),
                            count: '$bookedOnline',
                            color: Colors.blue),
                        const SizedBox(width: 8),
                        _buildMetricChip(
                            label: context.tr('Walk-in / Blocked'),
                            count: '$blockedOrWalkIn',
                            color: Colors.orange),
                        const SizedBox(width: 8),
                        _buildMetricChip(
                            label: context.tr('Total'), count: '$total', color: Colors.grey),
                      ],
                    ),
                    AppSpacing.gapLg,

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(context.tr('Daily Slot Matrix'), style: AppTypography.h3),
                        Text(
                          context.tr('Tap slot to block or book walk-in'),
                          style: AppTypography.caption,
                        ),
                      ],
                    ),
                    AppSpacing.gapSm,

                    // Slot Items List
                    if (slots.isEmpty)
                      Center(
                        child: Padding(
                          padding: EdgeInsets.all(24.0),
                          child: Text(context.tr('No slots scheduled for this date.')),
                        ),
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: slots.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final slot = slots[index];
                          return _buildSlotTile(context, ref, slot, venueId);
                        },
                      ),
                  ],
                );
              },
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (err, _) => Center(child: Text(context.tr('Error loading slots: {err}', {'err': '$err'}))),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.groundAdd),
        icon: const Icon(Icons.add_business_rounded),
        label: Text(context.tr('Add Ground / Turf')),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildDateSelector(
      BuildContext context, WidgetRef ref, DateTime selectedDate) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final dayAfter = today.add(const Duration(days: 2));

    bool isSameDay(DateTime a, DateTime b) =>
        a.year == b.year && a.month == b.month && a.day == b.day;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildDateChip(
            label: context.tr('Today'),
            isSelected: isSameDay(selectedDate, today),
            onTap: () =>
                ref.read(venueSelectedDateProvider.notifier).state = today,
          ),
          const SizedBox(width: 8),
          _buildDateChip(
            label: context.tr('Tomorrow'),
            isSelected: isSameDay(selectedDate, tomorrow),
            onTap: () =>
                ref.read(venueSelectedDateProvider.notifier).state = tomorrow,
          ),
          const SizedBox(width: 8),
          _buildDateChip(
            label: context.tr('Day After'),
            isSelected: isSameDay(selectedDate, dayAfter),
            onTap: () =>
                ref.read(venueSelectedDateProvider.notifier).state = dayAfter,
          ),
          const SizedBox(width: 8),
          ActionChip(
            avatar: const Icon(Icons.calendar_month_rounded, size: 16),
            label: Text(
              '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
              style: const TextStyle(fontSize: 12),
            ),
            onPressed: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: selectedDate,
                firstDate: today.subtract(const Duration(days: 7)),
                lastDate: today.add(const Duration(days: 60)),
              );
              if (picked != null) {
                ref.read(venueSelectedDateProvider.notifier).state = picked;
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDateChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.primary.withAlpha(40),
      labelStyle: TextStyle(
        color: isSelected ? AppColors.primary : Colors.grey.shade400,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }

  Widget _buildMetricChip({
    required String label,
    required String count,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: color.withAlpha(20),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withAlpha(50)),
        ),
        child: Column(
          children: [
            Text(
              count,
              style: TextStyle(
                  color: color, fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(color: color, fontSize: 10),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSlotTile(
    BuildContext context,
    WidgetRef ref,
    VenueSlot slot,
    String venueId,
  ) {
    Color statusColor;
    String statusText;
    IconData statusIcon;

    switch (slot.status) {
      case SlotStatus.available:
        statusColor = Colors.green;
        statusText = 'AVAILABLE';
        statusIcon = Icons.check_circle_outline_rounded;
        break;
      case SlotStatus.booked:
        statusColor = Colors.blue;
        statusText = slot.isCheckedIn ? 'CHECKED IN' : 'ONLINE BOOKED';
        statusIcon = slot.isCheckedIn
            ? Icons.verified_user_rounded
            : Icons.receipt_long_rounded;
        break;
      case SlotStatus.blocked:
        statusColor =
            slot.bookedByName != null ? Colors.purple : Colors.orange;
        statusText =
            slot.bookedByName != null ? 'OFFLINE WALK-IN' : 'BLOCKED';
        statusIcon = slot.bookedByName != null
            ? Icons.person_pin_rounded
            : Icons.block_rounded;
        break;
      case SlotStatus.held:
        statusColor = Colors.amber;
        statusText = 'IN CHECKOUT';
        statusIcon = Icons.hourglass_top_rounded;
        break;
      case SlotStatus.expired:
        statusColor = Colors.grey;
        statusText = 'EXPIRED';
        statusIcon = Icons.history_rounded;
        break;
    }

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: statusColor.withAlpha(60)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => _showSlotActionModal(context, ref, slot, venueId),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: statusColor.withAlpha(20),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(statusIcon, color: statusColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${slot.startTime} - ${slot.endTime}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 2),
                    if (slot.bookedByName != null)
                      Text(
                        '👤 ${slot.bookedByName} ${slot.bookedByPhone != null ? "(${slot.bookedByPhone})" : ""}',
                        style: AppTypography.caption
                            .copyWith(color: statusColor),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      )
                    else if (slot.notes != null)
                      Text(
                        'ℹ️ ${slot.notes}',
                        style: AppTypography.caption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      )
                    else
                      Text(
                        context.tr('Rate: ₹{toInt} / hr', {'toInt': '${slot.price.toInt()}'}),
                        style: AppTypography.caption,
                      ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withAlpha(25),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right_rounded,
                  size: 18, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  void _showSlotActionModal(
    BuildContext context,
    WidgetRef ref,
    VenueSlot slot,
    String venueId,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${slot.startTime} - ${slot.endTime}',
                    style: AppTypography.h2,
                  ),
                  Text(
                    '₹${slot.price.toInt()}',
                    style: AppTypography.h3.copyWith(color: AppColors.primary),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                ctx.tr('Status: {toUpperCase}', {'toUpperCase': '${slot.status.name.toUpperCase()}'}),
                style: AppTypography.caption,
              ),
              const Divider(height: 24),

              // Actions depending on current slot status
              if (slot.status == SlotStatus.available) ...[
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.purple,
                    child: Icon(Icons.person_add_rounded, color: Colors.white),
                  ),
                  title: Text(ctx.tr('Book Offline Walk-in (Phone/Cash)')),
                  subtitle: Text(
                      ctx.tr('Record a phone or counter customer and lock slot')),
                  onTap: () {
                    Navigator.pop(ctx);
                    _showWalkInBookingDialog(context, ref, slot, venueId);
                  },
                ),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.orange,
                    child: Icon(Icons.block_rounded, color: Colors.white),
                  ),
                  title: Text(ctx.tr('Block Slot (Maintenance / Rain)')),
                  subtitle:
                      Text(ctx.tr('Temporarily hide slot from online players')),
                  onTap: () async {
                    Navigator.pop(ctx);
                    await ref
                        .read(venueSlotsControllerProvider(venueId).notifier)
                        .toggleBlockSlot(slot.id,
                            reason: 'Maintenance & field care');
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(ctx.tr('Slot blocked from online bookings.')),
                          backgroundColor: Colors.orange,
                        ),
                      );
                    }
                  },
                ),
              ] else if (slot.status == SlotStatus.blocked) ...[
                if (slot.bookedByName != null) ...[
                  ListTile(
                    leading: const Icon(Icons.person_rounded, color: Colors.purple),
                    title: Text(ctx.tr('Customer: {bookedByName}', {'bookedByName': '${slot.bookedByName}'})),
                    subtitle: Text('Phone: ${slot.bookedByPhone ?? "N/A"}'),
                  ),
                ],
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.green,
                    child: Icon(Icons.check_circle_outline_rounded,
                        color: Colors.white),
                  ),
                  title: Text(ctx.tr('Release Slot (Make Available Online)')),
                  subtitle: Text(ctx.tr('Allow online players to book this slot')),
                  onTap: () async {
                    Navigator.pop(ctx);
                    await ref
                        .read(venueSlotsControllerProvider(venueId).notifier)
                        .toggleBlockSlot(slot.id);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(ctx.tr('Slot is now available for booking!')),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  },
                ),
              ] else if (slot.status == SlotStatus.booked) ...[
                ListTile(
                  leading: const Icon(Icons.account_circle_rounded,
                      color: Colors.blue),
                  title: Text('Player: ${slot.bookedByName ?? "Online Player"}'),
                  subtitle: Text(
                      'Phone: ${slot.bookedByPhone ?? "+91 98XXX XXXXX"} • Paid Online'),
                ),
                if (!slot.isCheckedIn)
                  ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Colors.blue,
                      child: Icon(Icons.how_to_reg_rounded, color: Colors.white),
                    ),
                    title: Text(ctx.tr('Mark Player Checked-in')),
                    subtitle:
                        Text(ctx.tr('Verify arrival at turf reception')),
                    onTap: () async {
                      Navigator.pop(ctx);
                      await ref
                          .read(venueSlotsControllerProvider(venueId).notifier)
                          .checkInPlayer(slot.id);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(ctx.tr('Player checked in successfully!')),
                            backgroundColor: Colors.blue,
                          ),
                        );
                      }
                    },
                  )
                else
                  ListTile(
                    leading: Icon(Icons.verified_rounded, color: Colors.green),
                    title: Text(ctx.tr('Player has Checked In')),
                    subtitle: Text(ctx.tr('Arrival verified at counter')),
                  ),
              ],
            ],
          ),
        );
      },
    );
  }

  void _showWalkInBookingDialog(
    BuildContext context,
    WidgetRef ref,
    VenueSlot slot,
    String venueId,
  ) {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (dlgCtx) {
        return AlertDialog(
          title: Text(context.tr('Walk-in Booking ({startTime})', {'startTime': '${slot.startTime}'})),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(
                  labelText: context.tr('Customer / Team Name'),
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: context.tr('Phone Number'),
                  prefixIcon: Icon(Icons.phone),
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dlgCtx),
              child: Text(context.tr('Cancel')),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = nameCtrl.text.trim();
                final phone = phoneCtrl.text.trim();
                if (name.isEmpty) return;

                Navigator.pop(dlgCtx);
                await ref
                    .read(venueSlotsControllerProvider(venueId).notifier)
                    .bookWalkInSlot(
                      slotId: slot.id,
                      customerName: name,
                      customerPhone: phone.isEmpty ? null : phone,
                    );
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          context.tr('Slot booked for {name}! Blocked from online booking.', {'name': '$name'})),
                      backgroundColor: Colors.purple,
                    ),
                  );
                }
              },
              child: Text(context.tr('Confirm Cash/UPI')),
            ),
          ],
        );
      },
    );
  }
}

