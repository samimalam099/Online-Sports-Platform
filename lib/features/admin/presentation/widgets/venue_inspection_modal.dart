import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../grounds/domain/entities/sports_venue.dart';
import 'admin_status_badge.dart';

class VenueInspectionModal extends StatefulWidget {
  final SportsVenue venue;
  final VoidCallback onApprove;
  final ValueChanged<String> onReject;

  const VenueInspectionModal({
    super.key,
    required this.venue,
    required this.onApprove,
    required this.onReject,
  });

  static Future<void> show({
    required BuildContext context,
    required SportsVenue venue,
    required VoidCallback onApprove,
    required ValueChanged<String> onReject,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => VenueInspectionModal(
        venue: venue,
        onApprove: onApprove,
        onReject: onReject,
      ),
    );
  }

  @override
  State<VenueInspectionModal> createState() => _VenueInspectionModalState();
}

class _VenueInspectionModalState extends State<VenueInspectionModal> {
  final _rejectionController = TextEditingController();
  String? _selectedReasonTemplate;

  final List<String> _reasonTemplates = const [
    'Incomplete or blurry venue cover photos',
    'Invalid or unverified street address',
    'Unusual or unrealistic hourly pricing',
    'Duplicate venue listing detected',
    'Missing safety or parking amenities info',
  ];

  @override
  void dispose() {
    _rejectionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final venue = widget.venue;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        18,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle Bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Header Title
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        venue.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      AdminStatusBadge(
                        status: venue.isVerified ? 'VERIFIED' : 'PENDING_APPROVAL',
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const Divider(height: 24),

            // Inspection Body Scroll
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Cover Photo Preview
                    if (venue.coverImage.isNotEmpty)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: AspectRatio(
                          aspectRatio: 16 / 9,
                          child: Image.network(
                            venue.coverImage,
                            fit: BoxFit.cover,
                            cacheWidth: 500,
                            errorBuilder: (_, __, ___) => Container(
                              color: Colors.grey.shade200,
                              child: const Icon(
                                Icons.sports_soccer_rounded,
                                size: 48,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: 16),

                    // Venue Metadata Details
                    _buildDetailRow(
                      context,
                      icon: Icons.category_outlined,
                      label: context.tr('Category / Ground Type'),
                      value: venue.groundTypeDisplayName,
                    ),
                    _buildDetailRow(
                      context,
                      icon: Icons.currency_rupee_outlined,
                      label: context.tr('Standard Fee (Per Hour)'),
                      value: '₹${(venue.startingPriceInPaise / 100).toStringAsFixed(0)} / hr',
                    ),
                    _buildDetailRow(
                      context,
                      icon: Icons.location_on_outlined,
                      label: context.tr('Address & Location'),
                      value: '${venue.address}, ${venue.city}, ${venue.state}',
                    ),
                    if (venue.contactPhone.isNotEmpty)
                      _buildDetailRow(
                        context,
                        icon: Icons.phone_outlined,
                        label: context.tr('Owner Contact'),
                        value: venue.contactPhone,
                      ),
                    const SizedBox(height: 16),

                    // Amenities Tags
                    if (venue.facilities.isNotEmpty) ...[
                      Text(
                        context.tr('Venue Amenities'),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: venue.facilities.map((am) {
                          return Chip(
                            label: Text(
                              am.replaceAll('_', ' '),
                              style: const TextStyle(fontSize: 11),
                            ),
                            visualDensity: VisualDensity.compact,
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Rejection Template Selector
                    Text(
                      context.tr('Rejection Reason (If rejecting listing)'),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: _reasonTemplates.map((tmpl) {
                        final isSelected = _selectedReasonTemplate == tmpl;
                        return ChoiceChip(
                          label: Text(context.tr(tmpl)),
                          selected: isSelected,
                          onSelected: (_) {
                            setState(() {
                              _selectedReasonTemplate = tmpl;
                              _rejectionController.text = tmpl;
                            });
                          },
                          labelStyle: TextStyle(
                            fontSize: 10,
                            color: isSelected ? AppColors.error : null,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                          selectedColor: AppColors.error.withValues(alpha: 0.12),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _rejectionController,
                      maxLines: 2,
                      decoration: InputDecoration(
                        hintText: context.tr('Enter specific reason for rejection...'),
                        isDense: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Action Buttons Row (Approve vs Reject)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: const BorderSide(color: AppColors.error),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.cancel_outlined, size: 18),
                    label: Text(context.tr('Reject Venue')),
                    onPressed: () {
                      final reason = _rejectionController.text.trim();
                      Navigator.of(context).pop();
                      widget.onReject(reason.isNotEmpty
                          ? reason
                          : 'Venue details failed admin verification guidelines.');
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.check_circle_outline, size: 18),
                    label: Text(context.tr('Approve & Verify')),
                    onPressed: () {
                      Navigator.of(context).pop();
                      widget.onApprove();
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
