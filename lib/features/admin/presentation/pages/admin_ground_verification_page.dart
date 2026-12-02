import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../grounds/domain/entities/sports_venue.dart';
import '../../../grounds/presentation/providers/ground_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class AdminGroundVerificationPage extends ConsumerStatefulWidget {
  const AdminGroundVerificationPage({super.key});

  @override
  ConsumerState<AdminGroundVerificationPage> createState() => _AdminGroundVerificationPageState();
}

class _AdminGroundVerificationPageState extends ConsumerState<AdminGroundVerificationPage> {
  String _selectedStatusFilter = 'PENDING_VERIFICATION';
  List<SportsVenue> _requests = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadVerificationRequests();
  }

  Future<void> _loadVerificationRequests() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final remoteDS = ref.read(groundRemoteDataSourceProvider);
      final statusParam = _selectedStatusFilter == 'ALL' ? null : _selectedStatusFilter;
      final list = await remoteDS.fetchGroundVerificationRequests(status: statusParam);
      if (mounted) {
        setState(() {
          _requests = list;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _verifyGround(SportsVenue venue) async {
    try {
      final remoteDS = ref.read(groundRemoteDataSourceProvider);
      await remoteDS.verifyGround(venue.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('"{name}" has been approved & verified!', {'name': '${venue.name}'})),
            backgroundColor: AppColors.primary,
          ),
        );
        _loadVerificationRequests();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('Failed to verify: {toString}', {'toString': '${e.toString()}'}))),
        );
      }
    }
  }

  Future<void> _rejectGround(SportsVenue venue) async {
    final reasonController = TextEditingController();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.tr('Reject "{name}"', {'name': '${venue.name}'})),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(ctx.tr('Enter reason for rejecting this ground registration:')),
            const SizedBox(height: 8),
            TextField(
              controller: reasonController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: ctx.tr('e.g. Incomplete address, improper pitch photos, etc.'),
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(ctx.tr('Cancel'))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(ctx.tr('Reject Registration')),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final reason = reasonController.text.trim();
      try {
        final remoteDS = ref.read(groundRemoteDataSourceProvider);
        await remoteDS.rejectGround(venue.id, reason.isNotEmpty ? reason : 'Criteria not met.');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.tr('"{name}" registration rejected.', {'name': '${venue.name}'}))),
          );
          _loadVerificationRequests();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.tr('Failed to reject: {toString}', {'toString': '${e.toString()}'}))),
          );
        }
      }
    }
  }

  Future<void> _suspendGround(SportsVenue venue) async {
    final reasonController = TextEditingController();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.tr('Suspend "{name}"', {'name': '${venue.name}'})),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(ctx.tr('Enter reason for suspending this ground listing:')),
            const SizedBox(height: 8),
            TextField(
              controller: reasonController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: ctx.tr('e.g., Owner compliance issue or complaint.'),
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(ctx.tr('Cancel'))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.purple),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(ctx.tr('Suspend Listing')),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final reason = reasonController.text.trim();
      try {
        final remoteDS = ref.read(groundRemoteDataSourceProvider);
        await remoteDS.suspendGround(venue.id, reason.isNotEmpty ? reason : 'Admin suspension.');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.tr('"{name}" suspended.', {'name': '${venue.name}'}))),
          );
          _loadVerificationRequests();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.tr('Failed to suspend: {toString}', {'toString': '${e.toString()}'}))),
          );
        }
      }
    }
  }

  Future<void> _restoreGround(SportsVenue venue) async {
    try {
      final remoteDS = ref.read(groundRemoteDataSourceProvider);
      await remoteDS.restoreGround(venue.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('"{name}" restored and set to VERIFIED!', {'name': '${venue.name}'})),
            backgroundColor: AppColors.primary,
          ),
        );
        _loadVerificationRequests();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('Failed to restore: {toString}', {'toString': '${e.toString()}'}))),
        );
      }
    }
  }

  Future<void> _deleteGround(SportsVenue venue) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.tr('Delete "{name}"?', {'name': '${venue.name}'})),
        content: Text(ctx.tr('Are you sure you want to permanently delete this ground from the backend platform? This action cannot be undone.')),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(ctx.tr('Cancel'))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(ctx.tr('Permanently Delete'), style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        final remoteDS = ref.read(groundRemoteDataSourceProvider);
        await remoteDS.deleteGround(venue.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.tr('"{name}" deleted successfully.', {'name': '${venue.name}'}))),
          );
          _loadVerificationRequests();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.tr('Failed to delete: {toString}', {'toString': '${e.toString()}'}))),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(
        title: Text(context.tr('Ground Verification Requests')),
        backgroundColor: AppColors.surface,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadVerificationRequests,
            tooltip: context.tr('Refresh Requests'),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Tabs Bar
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterTab('PENDING_VERIFICATION', 'Pending Verification'),
                  const SizedBox(width: 8),
                  _buildFilterTab('VERIFIED', 'Verified & Live'),
                  const SizedBox(width: 8),
                  _buildFilterTab('REJECTED', 'Rejected'),
                  const SizedBox(width: 8),
                  _buildFilterTab('SUSPENDED', 'Suspended'),
                  const SizedBox(width: 8),
                  _buildFilterTab('ALL', 'All Grounds'),
                ],
              ),
            ),
          ),
          const Divider(height: 1),

          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(context.tr('Error: {errorMessage}', {'errorMessage': '$_errorMessage'}), style: const TextStyle(color: Colors.red)),
                            const SizedBox(height: 8),
                            ElevatedButton(
                              onPressed: _loadVerificationRequests,
                              child: Text(context.tr('Retry')),
                            ),
                          ],
                        ),
                      )
                    : _requests.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.verified_outlined, size: 64, color: Colors.grey.shade400),
                                const SizedBox(height: 12),
                                Text(
                                  context.tr('No requests found for this filter.'),
                                  style: AppTypography.subtitle1.copyWith(color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _loadVerificationRequests,
                            child: ListView.separated(
                              padding: const EdgeInsets.all(16.0),
                              itemCount: _requests.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 12),
                              itemBuilder: (context, idx) {
                                final venue = _requests[idx];
                                return _buildAdminGroundCard(venue);
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTab(String key, String label) {
    final isSelected = _selectedStatusFilter == key;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: AppColors.primary,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : AppColors.textPrimary,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      onSelected: (selected) {
        if (selected) {
          setState(() => _selectedStatusFilter = key);
          _loadVerificationRequests();
        }
      },
    );
  }

  Widget _buildAdminGroundCard(SportsVenue venue) {
    final status = venue.verificationStatus;
    Color statusColor;
    String statusText;

    switch (status) {
      case 'VERIFIED':
        statusColor = Colors.green;
        statusText = 'VERIFIED & LIVE';
        break;
      case 'REJECTED':
        statusColor = Colors.red;
        statusText = 'REJECTED';
        break;
      case 'SUSPENDED':
        statusColor = Colors.purple;
        statusText = 'SUSPENDED';
        break;
      case 'PENDING_VERIFICATION':
      default:
        statusColor = Colors.orange.shade900;
        statusText = 'PENDING VERIFICATION';
        break;
    }

    final hourlyRate = (venue.startingPriceInPaise / 100).toStringAsFixed(0);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.radiusMd,
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header banner image & badge
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                child: Image.network(
                  venue.coverImage,
                  height: 140,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    height: 140,
                    color: Colors.grey.shade300,
                    child: const Icon(Icons.sports_soccer, size: 48, color: Colors.grey),
                  ),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    statusText,
                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),

          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  venue.name,
                  style: AppTypography.subtitle1.copyWith(fontWeight: FontWeight.bold, fontSize: 17),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, size: 14, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        context.tr('{formattedAddress} (GPS: {toStringAsFixed}, {toStringAsFixed2})', {'formattedAddress': '${venue.formattedAddress}', 'toStringAsFixed': '${venue.latitude.toStringAsFixed(4)}', 'toStringAsFixed2': '${venue.longitude.toStringAsFixed(4)}'}),
                        style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.phone_outlined, size: 14, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Text(context.tr('Contact: {contactPhone}', {'contactPhone': '${venue.contactPhone}'}), style: AppTypography.bodySmall),
                  ],
                ),
                const SizedBox(height: 8),

                // Sports & Facilities Chips
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    ...venue.sports.map((s) => Chip(
                          label: Text(s, style: const TextStyle(fontSize: 10)),
                          padding: EdgeInsets.zero,
                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          backgroundColor: AppColors.primary.withOpacity(0.1),
                        )),
                    ...venue.facilities.take(4).map((f) => Chip(
                          label: Text(f, style: const TextStyle(fontSize: 10)),
                          padding: EdgeInsets.zero,
                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          backgroundColor: Colors.grey.shade100,
                        )),
                  ],
                ),

                if (venue.rejectionReason != null && venue.rejectionReason!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(context.tr('Rejection Note: {rejectionReason}', {'rejectionReason': '${venue.rejectionReason}'}), style: const TextStyle(color: Colors.red, fontSize: 12)),
                ],
                if (venue.suspensionReason != null && venue.suspensionReason!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(context.tr('Suspension Note: {suspensionReason}', {'suspensionReason': '${venue.suspensionReason}'}), style: const TextStyle(color: Colors.purple, fontSize: 12)),
                ],

                const Divider(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(context.tr('₹{hourlyRate} / hr', {'hourlyRate': '$hourlyRate'}), style: AppTypography.subtitle1.copyWith(fontWeight: FontWeight.bold, color: AppColors.primary)),

                    Row(
                      children: [
                        if (status == 'PENDING_VERIFICATION' || status == 'REJECTED')
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            ),
                            onPressed: () => _verifyGround(venue),
                            icon: const Icon(Icons.check_circle, size: 16),
                            label: Text(context.tr('Approve')),
                          ),
                        if (status == 'PENDING_VERIFICATION') ...[
                          const SizedBox(width: 8),
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            ),
                            onPressed: () => _rejectGround(venue),
                            icon: const Icon(Icons.cancel, size: 16),
                            label: Text(context.tr('Reject')),
                          ),
                        ],
                        if (status == 'VERIFIED') ...[
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.purple,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            ),
                            onPressed: () => _suspendGround(venue),
                            icon: const Icon(Icons.block, size: 16),
                            label: Text(context.tr('Suspend')),
                          ),
                        ],
                        if (status == 'SUSPENDED' || status == 'REJECTED') ...[
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            ),
                            onPressed: () => _restoreGround(venue),
                            icon: const Icon(Icons.restore, size: 16),
                            label: Text(context.tr('Restore / Approve')),
                          ),
                        ],
                        const SizedBox(width: 8),
                        IconButton(
                          tooltip: context.tr('Delete Ground'),
                          icon: const Icon(Icons.delete_forever_rounded, color: Colors.red),
                          onPressed: () => _deleteGround(venue),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
