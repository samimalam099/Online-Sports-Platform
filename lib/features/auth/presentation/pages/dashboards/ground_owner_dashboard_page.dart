import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../../app/router/app_routes.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_typography.dart';
import '../../../../../core/theme/app_radius.dart';
import '../../../../grounds/domain/entities/sports_venue.dart';
import '../../../../grounds/presentation/pages/add_edit_ground_page.dart';
import '../../../../grounds/presentation/providers/ground_providers.dart';
import '../../../../payments/presentation/providers/payment_providers.dart';
import '../../../../notifications/presentation/providers/notification_providers.dart';
import '../../../../notifications/domain/entities/notification_enums.dart';
import '../../../../partner_dashboards/presentation/widgets/partner_notification_bell.dart';
import '../../providers/auth_notifier.dart';

import '../../../../../core/localization/app_localizations.dart';
class GroundOwnerDashboardPage extends ConsumerStatefulWidget {
  const GroundOwnerDashboardPage({super.key});

  @override
  ConsumerState<GroundOwnerDashboardPage> createState() => _GroundOwnerDashboardPageState();
}

class _GroundOwnerDashboardPageState extends ConsumerState<GroundOwnerDashboardPage> {
  List<SportsVenue> _myGrounds = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadMyGrounds();
  }

  Future<void> _loadMyGrounds() async {
    ref.invalidate(userWalletProvider);
    ref.invalidate(unreadNotificationCountProvider);
    ref.invalidate(notificationsListProvider);
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final remoteDS = ref.read(groundRemoteDataSourceProvider);
      final currentUserId = ref.read(currentUserProvider)?.id;
      final grounds = await remoteDS.fetchMyGrounds(ownerId: currentUserId);
      if (mounted) {
        setState(() {
          _myGrounds = grounds;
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

  Future<void> _resubmitGround(String groundId) async {
    try {
      final remoteDS = ref.read(groundRemoteDataSourceProvider);
      await remoteDS.submitForVerification(groundId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('Ground resubmitted for Admin Verification!')),
            backgroundColor: AppColors.primary,
          ),
        );
        _loadMyGrounds();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('Failed to resubmit: {toString}', {'toString': '${e.toString()}'}))),
        );
      }
    }
  }

  void _openAddGroundPage([SportsVenue? venue]) async {
    final res = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddEditGroundPage(initialVenue: venue),
      ),
    );
    if (res == true) {
      _loadMyGrounds();
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalGrounds = _myGrounds.length;
    final verifiedGrounds = _myGrounds.where((g) => g.verificationStatus == 'VERIFIED').length;
    final pendingGrounds = _myGrounds.where((g) => g.verificationStatus == 'PENDING_VERIFICATION').length;
    final rejectedGrounds = _myGrounds.where((g) => g.verificationStatus == 'REJECTED' || g.verificationStatus == 'SUSPENDED').length;

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(
        title: Text(context.tr('Ground Owner Dashboard')),
        backgroundColor: AppColors.lightSurface,
        elevation: 0,
        actions: [
          // Live Wallet Pill (Connected to Backend)
          Consumer(
            builder: (context, ref, _) {
              final walletAsync = ref.watch(userWalletProvider);
              final balanceStr = walletAsync.when(
                data: (w) {
                  final b = w.balance;
                  return '₹${b % 1 == 0 ? b.toInt().toString() : b.toStringAsFixed(2)}';
                },
                loading: () => '...',
                error: (_, __) => '₹0',
              );

              return InkWell(
                onTap: () => context.push(AppRoutes.wallet),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primaryGreen.withAlpha(25),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.primaryGreen.withAlpha(70)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.account_balance_wallet_rounded,
                        size: 15,
                        color: AppColors.primaryGreen,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        balanceStr,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryGreen,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          PartnerNotificationBell(
  title: context.tr('Ground Notifications'),
  allowedCategories: const {NotificationCategory.booking},
),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadMyGrounds,
            tooltip: context.tr('Refresh Grounds'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        onPressed: () => _openAddGroundPage(),
        icon: const Icon(Icons.add_location_alt, color: Colors.white),
        label: Text(context.tr('Register Ground'), style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: RefreshIndicator(
        onRefresh: _loadMyGrounds,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Header Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, Color(0xFF1E88E5)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: AppRadius.radiusLg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr('Ground Management Center'),
                      style: AppTypography.h3.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      context.tr('Register sports grounds, set slot pricing, and track admin verification status.'),
                      style: AppTypography.bodySmall.copyWith(color: Colors.white.withOpacity(0.9)),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),
              // Stats Summary Row
              Row(
                children: [
                  Expanded(child: _buildStatCard('Total Grounds', '$totalGrounds', Icons.sports_cricket, Colors.blue)),
                  const SizedBox(width: 8),
                  Expanded(child: _buildStatCard('Verified', '$verifiedGrounds', Icons.check_circle, Colors.green)),
                  const SizedBox(width: 8),
                  Expanded(child: _buildStatCard('Pending', '$pendingGrounds', Icons.pending, Colors.orange)),
                  const SizedBox(width: 8),
                  Expanded(child: _buildStatCard('Rejected', '$rejectedGrounds', Icons.error_outline, Colors.red)),
                ],
              ),

              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    context.tr('My Registered Grounds'),
                    style: AppTypography.subtitle1.copyWith(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  TextButton.icon(
                    onPressed: () => _openAddGroundPage(),
                    icon: const Icon(Icons.add, size: 18),
                    label: Text(context.tr('Add Ground')),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_errorMessage != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: AppRadius.radiusMd,
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Column(
                    children: [
                      Text(context.tr('Failed to load grounds: {errorMessage}', {'errorMessage': '$_errorMessage'}), style: const TextStyle(color: Colors.red)),
                      const SizedBox(height: 8),
                      ElevatedButton(onPressed: _loadMyGrounds, child: Text(context.tr('Retry'))),
                    ],
                  ),
                )
              else if (_myGrounds.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: AppRadius.radiusLg,
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.sports_soccer_outlined, size: 64, color: Colors.grey.shade400),
                      const SizedBox(height: 12),
                      Text(
                        context.tr('No Grounds Registered Yet'),
                        style: AppTypography.subtitle1.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        context.tr('Register your sports turf or court to start receiving online slot bookings.'),
                        textAlign: TextAlign.center,
                        style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                        onPressed: () => _openAddGroundPage(),
                        icon: const Icon(Icons.add_location_alt),
                        label: Text(context.tr('Register Ground Now')),
                      ),
                    ],
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _myGrounds.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, idx) {
                    final ground = _myGrounds[idx];
                    return _buildGroundItemCard(ground);
                  },
                ),

              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.radiusMd,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(value, style: AppTypography.subtitle1.copyWith(fontWeight: FontWeight.bold, fontSize: 16)),
          Text(label, style: TextStyle(fontSize: 10, color: AppColors.textSecondary), maxLines: 1),
        ],
      ),
    );
  }

  Widget _buildGroundItemCard(SportsVenue ground) {
    final status = ground.verificationStatus;
    Color statusBg;
    Color statusText;
    String statusLabel;
    IconData statusIcon;

    switch (status) {
      case 'VERIFIED':
        statusBg = Colors.green.shade50;
        statusText = Colors.green.shade800;
        statusLabel = 'VERIFIED & LIVE';
        statusIcon = Icons.verified;
        break;
      case 'REJECTED':
        statusBg = Colors.red.shade50;
        statusText = Colors.red.shade800;
        statusLabel = 'REJECTED';
        statusIcon = Icons.cancel;
        break;
      case 'SUSPENDED':
        statusBg = Colors.purple.shade50;
        statusText = Colors.purple.shade800;
        statusLabel = 'SUSPENDED';
        statusIcon = Icons.block;
        break;
      case 'PENDING_VERIFICATION':
      default:
        statusBg = Colors.orange.shade50;
        statusText = Colors.orange.shade900;
        statusLabel = 'PENDING VERIFICATION';
        statusIcon = Icons.hourglass_top;
        break;
    }

    final pricePerHour = (ground.startingPriceInPaise / 100).toStringAsFixed(0);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.radiusMd,
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                child: Image.network(
                  ground.coverImage,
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
                    color: statusBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: statusText.withOpacity(0.4)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIcon, color: statusText, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        statusLabel,
                        style: TextStyle(color: statusText, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ],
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
                  ground.name,
                  style: AppTypography.subtitle1.copyWith(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, size: 14, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '${ground.address}, ${ground.city}',
                        style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  children: ground.sports.map((s) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(s, style: const TextStyle(fontSize: 10, color: AppColors.primary, fontWeight: FontWeight.w600)),
                    );
                  }).toList(),
                ),

                if (status == 'REJECTED' && ground.rejectionReason != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Text(
                      context.tr('Rejection Reason: {rejectionReason}', {'rejectionReason': '${ground.rejectionReason}'}),
                      style: const TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  ),
                ],

                if (status == 'SUSPENDED' && ground.suspensionReason != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.purple.shade50,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: Colors.purple.shade200),
                    ),
                    child: Text(
                      context.tr('Suspension Reason: {suspensionReason}', {'suspensionReason': '${ground.suspensionReason}'}),
                      style: const TextStyle(color: Colors.purple, fontSize: 12),
                    ),
                  ),
                ],

                const Divider(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      context.tr('₹{pricePerHour} / hr', {'pricePerHour': '$pricePerHour'}),
                      style: AppTypography.subtitle1.copyWith(fontWeight: FontWeight.bold, color: AppColors.primary),
                    ),
                    Row(
                      children: [
                        if (status == 'REJECTED') ...[
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.primary,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            ),
                            onPressed: () => _resubmitGround(ground.id),
                            icon: const Icon(Icons.refresh, size: 16),
                            label: Text(context.tr('Resubmit')),
                          ),
                          const SizedBox(width: 8),
                        ],
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          ),
                          onPressed: () => _openAddGroundPage(ground),
                          icon: const Icon(Icons.edit, size: 16),
                          label: Text(context.tr('Edit')),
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
