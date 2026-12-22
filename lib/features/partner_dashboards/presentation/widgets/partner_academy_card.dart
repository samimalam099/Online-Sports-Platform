import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/image_url_helper.dart';
import '../../../academies/data/models/academy_model.dart';
import '../../../academies/presentation/providers/academy_providers.dart';
import '../../../academies/presentation/widgets/academy_practice_slots_widget.dart';
import 'academy_bookings_modal.dart';
import 'academy_form_dialog.dart';
import 'ground_and_academy_booking_policy_modal.dart';

import '../../../../core/localization/app_localizations.dart';
class PartnerAcademyCard extends ConsumerStatefulWidget {
  final AcademyModel academy;

  const PartnerAcademyCard({super.key, required this.academy});

  @override
  ConsumerState<PartnerAcademyCard> createState() => _PartnerAcademyCardState();
}

class _PartnerAcademyCardState extends ConsumerState<PartnerAcademyCard> {
  late Future<List<Map<String, dynamic>>> _membershipsFuture;

  @override
  void initState() {
    super.initState();
    _membershipsFuture = ref
        .read(academyRemoteDataSourceProvider)
        .fetchAcademyMemberships(widget.academy.id);
  }

  @override
  void didUpdateWidget(covariant PartnerAcademyCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.academy.id != widget.academy.id) {
      _membershipsFuture = ref
          .read(academyRemoteDataSourceProvider)
          .fetchAcademyMemberships(widget.academy.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final academy = widget.academy;
    final isVerified = academy.isVerified;
    final statusColor =
        isVerified ? Colors.green.shade700 : Colors.amber.shade900;
    final statusText = isVerified ? 'VERIFIED' : 'PENDING';

    return Card(
      elevation: 2,
      shadowColor: Colors.purple.withAlpha(20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.purple.withAlpha(30)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: academy.coverImage.startsWith('data:image')
                      ? Image.memory(
                          base64Decode(academy.coverImage.substring(
                              academy.coverImage.indexOf(',') + 1)),
                          width: 76,
                          height: 76,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 76,
                            height: 76,
                            color: Colors.purple.shade50,
                            child: const Icon(
                              Icons.school_rounded,
                              color: Colors.purple,
                              size: 36,
                            ),
                          ),
                        )
                      : Image.network(
                          ImageUrlHelper.normalize(academy.coverImage),
                          width: 76,
                          height: 76,
                          cacheWidth: 300,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 76,
                            height: 76,
                            color: Colors.purple.shade50,
                            child: const Icon(
                              Icons.school_rounded,
                              color: Colors.purple,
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
                              academy.name,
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
                              border: Border.all(
                                color: statusColor.withAlpha(80),
                              ),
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
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined,
                              size: 14, color: Colors.grey),
                          const SizedBox(width: 2),
                          Expanded(
                            child: Text(
                              '${academy.city}, ${academy.state}',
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
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.phone_outlined,
                              size: 14, color: Colors.grey),
                          const SizedBox(width: 2),
                          Expanded(
                            child: Text(
                              academy.contactPhone.isNotEmpty
                                  ? academy.contactPhone
                                  : context.tr('Contact N/A'),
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
            if (academy.sports.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: academy.sports.map((sport) {
                  return Chip(
                    label: Text(
                      sport,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    backgroundColor: Colors.purple.withAlpha(15),
                    side: BorderSide(color: Colors.purple.withAlpha(40)),
                  );
                }).toList(),
              ),
            ],
            if (academy.facilities.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: academy.facilities.map((fac) {
                  final facName = fac['name']?.toString() ?? 'Facility';
                  return Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.purple.shade50,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: Colors.purple.shade100),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.check_circle_rounded,
                            size: 10, color: Colors.purple),
                        const SizedBox(width: 3),
                        Text(
                          facName,
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.purple.shade900,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ],

            // Quick Academy Membership & Practice Slot Summary Bar (Card Side Info)
            InkWell(
              onTap: () => AcademyBookingsModal.show(context, ref, academy),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                margin: const EdgeInsets.only(top: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.purple.withAlpha(12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.purple.withAlpha(30)),
                ),
                child: FutureBuilder(
                  future: _membershipsFuture,
                  builder: (context,
                      AsyncSnapshot<List<Map<String, dynamic>>> snapshot) {
                    final enrolledCount = snapshot.data?.length ?? 0;
                    return Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.school_outlined,
                                size: 14, color: Colors.purple),
                            const SizedBox(width: 6),
                            Text(
                              context.tr('Academy Slots Status:'),
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Colors.purple,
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
                                color: enrolledCount > 0
                                    ? Colors.purple.shade100
                                    : Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                context.tr('🎓 {enrolledCount} Enrolled', {'enrolledCount': '$enrolledCount'}),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: enrolledCount > 0
                                      ? Colors.purple.shade900
                                      : Colors.grey.shade700,
                                ),
                              ),
                            ),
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
                                context.tr('🟢 Batches Open'),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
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
            // Academy Admission Policy Info Bar
            InkWell(
              onTap: () => GroundAndAcademyBookingPolicyModal.show(context),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.purple.withAlpha(8),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.purple.withAlpha(25)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.verified_outlined,
                        size: 14, color: Colors.purple),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        context.tr('Admission Policy: 100% Refund (>=24h prior to batch)'),
                        style: TextStyle(fontSize: 10.5, color: Colors.purple),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(width: 4),
                    Text(
                      context.tr('View Policy'),
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                        color: Colors.purple,
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded,
                        size: 14, color: Colors.purple),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => AcademyFormDialog.show(
                      context,
                      ref,
                      academy: academy,
                    ),
                    icon: const Icon(Icons.edit_rounded, size: 12),
                    label: Text(context.tr('Edit'), style: TextStyle(fontSize: 11)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.purple,
                      side: const BorderSide(color: Colors.purple),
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
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (ctx) => Container(
                          decoration: BoxDecoration(
                            color: Theme.of(context).scaffoldBackgroundColor,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(20),
                            ),
                          ),
                          padding: const EdgeInsets.all(16),
                          child: DraggableScrollableSheet(
                            initialChildSize: 0.8,
                            maxChildSize: 0.95,
                            minChildSize: 0.5,
                            expand: false,
                            builder: (_, scrollCtrl) => SingleChildScrollView(
                              controller: scrollCtrl,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          ctx.tr('{name} - Practice Slots', {'name': '${academy.name}'}),
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.close),
                                        onPressed: () => Navigator.pop(ctx),
                                      ),
                                    ],
                                  ),
                                  const Divider(),
                                  const SizedBox(height: 8),
                                  AcademyPracticeSlotsWidget(
                                    academyId: academy.id,
                                    isOwnerView: true,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.calendar_month_rounded, size: 12),
                    label: Text(context.tr('Slots'), style: TextStyle(fontSize: 11)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.purple,
                      side: const BorderSide(color: Colors.purple),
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
                        AcademyBookingsModal.show(context, ref, academy),
                    icon: const Icon(Icons.school_rounded, size: 12),
                    label: Text(
                      context.tr('Admissions'),
                      style: TextStyle(fontSize: 11),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple,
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
