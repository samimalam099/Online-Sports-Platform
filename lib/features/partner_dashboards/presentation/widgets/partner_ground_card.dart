import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/utils/image_url_helper.dart';
import '../../../grounds/domain/entities/sports_venue.dart';
import '../../../grounds/presentation/providers/ground_providers.dart';
import '../providers/business_owner_providers.dart';
import 'ground_bookings_modal.dart';
import 'ground_slots_modal.dart';
import 'ground_and_academy_booking_policy_modal.dart';

import '../../../../core/localization/app_localizations.dart';
class PartnerGroundCard extends ConsumerStatefulWidget {
  final SportsVenue venue;

  const PartnerGroundCard({super.key, required this.venue});

  @override
  ConsumerState<PartnerGroundCard> createState() => _PartnerGroundCardState();
}

class _PartnerGroundCardState extends ConsumerState<PartnerGroundCard> {
  late Future<List<Map<String, dynamic>>> _bookingsFuture;

  @override
  void initState() {
    super.initState();
    _bookingsFuture = ref
        .read(groundRemoteDataSourceProvider)
        .fetchOwnerBookings(widget.venue.id);
  }

  @override
  void didUpdateWidget(covariant PartnerGroundCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.venue.id != widget.venue.id) {
      _bookingsFuture = ref
          .read(groundRemoteDataSourceProvider)
          .fetchOwnerBookings(widget.venue.id);
    }
  }

  Future<void> _showEditPlayingAreaDialog(
    BuildContext context,
    SportsVenue venue,
  ) async {
    final controller = TextEditingController(text: venue.groundAreaText);
    bool saving = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(context.tr('Edit Playing Area')),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(
              labelText: context.tr('Playing Area / Dimensions'),
              hintText: 'e.g. 4,650 sq. ft. (27m x 16m)',
              border: const OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.of(dialogContext).pop(),
              child: Text(context.tr('Cancel')),
            ),
            ElevatedButton(
              onPressed: saving
                  ? null
                  : () async {
                      final newArea = controller.text.trim();
                      if (newArea.isEmpty) return;
                      setDialogState(() => saving = true);

                      final areaLine = 'Playing Area: $newArea';
                      final existing = venue.description.trim();
                      final lineRegex = RegExp(
                        r'^Playing Area:.*$',
                        multiLine: true,
                        caseSensitive: false,
                      );
                      final updatedDesc = lineRegex.hasMatch(existing)
                          ? existing.replaceFirst(lineRegex, areaLine)
                          : (existing.isEmpty ? areaLine : '$existing\n$areaLine');

                      try {
                        await ref
                            .read(groundRemoteDataSourceProvider)
                            .updateGround(venue.id, {'description': updatedDesc});
                        ref.invalidate(myGroundsProvider);
                        await ref
                            .read(myGroundsNotifierProvider.notifier)
                            .refresh();
                        if (dialogContext.mounted) {
                          Navigator.of(dialogContext).pop();
                        }
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(context.tr('Playing area updated')),
                            ),
                          );
                        }
                      } catch (e) {
                        setDialogState(() => saving = false);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                context.tr('Failed: {e}', {'e': '$e'}),
                              ),
                            ),
                          );
                        }
                      }
                    },
              child: saving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(context.tr('Save')),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final venue = widget.venue;
    final status = venue.verificationStatus;
    Color statusColor = Colors.amber.shade900;
    String statusText = status.isNotEmpty ? status : 'PENDING';

    if (status == 'VERIFIED' || venue.isVerified) {
      statusColor = Colors.green.shade700;
      statusText = 'VERIFIED';
    } else if (status == 'REJECTED') {
      statusColor = Colors.red.shade700;
    } else if (status == 'SUSPENDED') {
      statusColor = Colors.deepOrange.shade700;
    }

    final priceRupees = (venue.startingPriceInPaise / 100).toStringAsFixed(0);

    return Card(
      elevation: 2,
      shadowColor: Colors.black.withAlpha(20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.primary.withAlpha(30)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Thumbnail + Info + Status Badge
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    ImageUrlHelper.normalize(venue.coverImage),
                    width: 76,
                    height: 76,
                    cacheWidth: 300,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 76,
                      height: 76,
                      color: AppColors.primary.withAlpha(25),
                      child: const Icon(
                        Icons.stadium_rounded,
                        color: AppColors.primary,
                        size: 36,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              venue.name,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withAlpha(20),
                              borderRadius: BorderRadius.circular(6),
                              border:
                                  Border.all(color: statusColor.withAlpha(80)),
                            ),
                            child: Text(
                              statusText,
                              style: TextStyle(
                                color: statusColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      // Ground Type Category Tag
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '${venue.groundTypeIcon} ${venue.groundTypeDisplayName}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Colors.blue.shade900,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined,
                              size: 14, color: Colors.grey),
                          const SizedBox(width: 2),
                          Expanded(
                            child: Text(
                              venue.shortLocation,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Middle Badges: Area & Rate
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Ground Area Badge (Tap to Edit)
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _showEditPlayingAreaDialog(context, venue),
                      behavior: HitTestBehavior.opaque,
                      child: Row(
                        children: [
                          const Icon(
                            Icons.aspect_ratio_rounded,
                            size: 16,
                            color: Colors.amber,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      context.tr('Playing Area'),
                                      style: const TextStyle(
                                          fontSize: 10, color: Colors.grey),
                                    ),
                                    const SizedBox(width: 4),
                                    const Icon(Icons.edit_rounded,
                                        size: 11, color: AppColors.primary),
                                  ],
                                ),
                                Text(
                                  venue.groundAreaText,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.amber.shade900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Hourly Rate (Tap to Edit)
                  GestureDetector(
                    onTap: () =>
                        GroundSlotsModal.showEditGroundSlotPricingDialog(
                      context,
                      ref,
                      venue,
                      (fn) {},
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              context.tr('Hourly Rate'),
                              style:
                                  TextStyle(fontSize: 10, color: Colors.grey),
                            ),
                            SizedBox(width: 4),
                            Icon(Icons.edit_rounded,
                                size: 11, color: AppColors.primary),
                          ],
                        ),
                        Text(
                          context.tr('₹{priceRupees} / hr', {'priceRupees': '$priceRupees'}),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Quick Slot & Booking Info Card Bar (Card Side Info)
            InkWell(
              onTap: () => GroundBookingsModal.show(context, ref, venue),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                margin: const EdgeInsets.only(top: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.primary.withAlpha(30)),
                ),
                child: FutureBuilder(
                  future: _bookingsFuture,
                  builder: (context,
                      AsyncSnapshot<List<Map<String, dynamic>>> snapshot) {
                    final bookingsCount = snapshot.data?.length ?? 0;
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              size: 14,
                              color: AppColors.primary,
                            ),
                            SizedBox(width: 6),
                            Text(
                              context.tr('Live Slot Status:'),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                        Wrap(
                          spacing: 6,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.green.shade100,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                context.tr('🟢 Available'),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: bookingsCount > 0
                                    ? Colors.red.shade100
                                    : Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                bookingsCount > 0
                                    ? context.tr('🔴 {bookingsCount} Booked', {'bookingsCount': '$bookingsCount'})
                                    : context.tr('⚪ 0 Booked'),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: bookingsCount > 0
                                      ? Colors.red.shade900
                                      : Colors.grey.shade700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),

            const SizedBox(height: 10),
            // Venue Booking Policy Info Bar
            InkWell(
              onTap: () => GroundAndAcademyBookingPolicyModal.show(context),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.shield_outlined,
                        size: 14, color: AppColors.primaryGreen),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        context.tr('Booking Policy: 100% (>=24h) • 50% (12-24h) • RBI Protected'),
                        style: TextStyle(fontSize: 10.5, color: Colors.black87),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(width: 4),
                    Text(
                      context.tr('View / Edit'),
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded,
                        size: 14, color: AppColors.primary),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 14),

            // Bottom Actions Bar
            Row(
              children: [
                if (status == 'REJECTED') ...[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        try {
                          await ref
                              .read(groundRemoteDataSourceProvider)
                              .submitForVerification(venue.id);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(context.tr('Resubmitted for verification')),
                              ),
                            );
                          }
                          ref
                              .read(myGroundsNotifierProvider.notifier)
                              .refresh();
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(context.tr('Failed: {e}', {'e': '$e'}))),
                            );
                          }
                        }
                      },
                      icon: const Icon(Icons.upload_file_rounded, size: 14),
                      label: Text(
                        context.tr('Resubmit'),
                        style: TextStyle(fontSize: 11),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.orange,
                        side: const BorderSide(color: Colors.orange),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                ],
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        context.push('/grounds/${venue.id}/edit', extra: venue),
                    icon: const Icon(Icons.edit_rounded, size: 14),
                    label: Text(context.tr('Edit'), style: TextStyle(fontSize: 11)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => GroundSlotsModal.show(context, ref, venue),
                    icon: const Icon(Icons.calendar_month_rounded, size: 14),
                    label: Text(context.tr('Slots'), style: TextStyle(fontSize: 11)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () =>
                        GroundBookingsModal.show(context, ref, venue),
                    icon: const Icon(Icons.list_alt_rounded, size: 14),
                    label:
                        Text(context.tr('Bookings'), style: TextStyle(fontSize: 11)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
