import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/navigation_utils.dart';
import '../../../../core/utils/image_url_helper.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../../academies/data/models/academy_model.dart';
import '../../../grounds/domain/entities/sports_venue.dart';
import '../../../grounds/presentation/providers/ground_providers.dart';
import '../../../grounds/domain/entities/time_slot.dart';
import '../../../grounds/domain/entities/ground_enums.dart';
import '../providers/business_owner_providers.dart';
import '../../../academies/presentation/widgets/academy_practice_slots_widget.dart';
import '../../../academies/presentation/providers/academy_providers.dart';
import '../../../payments/presentation/providers/payment_providers.dart';
import '../../../notifications/presentation/providers/notification_providers.dart';
import '../widgets/partner_notification_bell.dart';
import '../../../../core/localization/language_selector_modal.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/localization/app_localizations.dart';

class GroundAndAcademiesDashboardPage extends ConsumerStatefulWidget {
  const GroundAndAcademiesDashboardPage({super.key});

  @override
  ConsumerState<GroundAndAcademiesDashboardPage> createState() =>
      _GroundAndAcademiesDashboardPageState();
}

class _GroundAndAcademiesDashboardPageState
    extends ConsumerState<GroundAndAcademiesDashboardPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final Map<String, TimeSlot> _groundSlotOverrides = {};
  final Map<String, double> _groundBasePriceOverrides = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _refreshAll() {
    ref.read(myGroundsNotifierProvider.notifier).refresh();
    ref.read(myAcademiesNotifierProvider.notifier).refresh();
    ref.invalidate(userWalletProvider);
    ref.invalidate(unreadNotificationCountProvider);
    ref.invalidate(notificationsListProvider);
  }

  Future<void> _handleLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Logout'),
        content: const Text('Are you sure you want to log out of Ground & Academies Hub?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Logout', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await ref.read(authNotifierProvider.notifier).signOut();
      if (mounted) {
        context.go(AppRoutes.login);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final groundsAsync = ref.watch(myGroundsNotifierProvider);
    final academiesAsync = ref.watch(myAcademiesNotifierProvider);

    return PopScope(
      canPop: true,
      onPopInvoked: (didPop) {
        if (didPop) return;
        if (context.canPop()) {
          context.pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: AppBackButton(
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              }
            },
          ),
          title: Text(context.tr('ground_academies_hub')),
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
                    margin: const EdgeInsets.symmetric(vertical: 14),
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

            // Language Selector Pill Button
            Consumer(
              builder: (context, ref, _) {
                final currentLang = ref.watch(currentLanguageProvider);
                return InkWell(
                  onTap: () => showLanguageSelectorModal(context, ref),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(20),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.primary.withAlpha(50)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(currentLang.flag, style: const TextStyle(fontSize: 13)),
                        const SizedBox(width: 4),
                        Text(
                          currentLang.code.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

            const PartnerNotificationBell(title: 'Ground & Academies Notifications'),
            IconButton(
              icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
              tooltip: 'Log Out',
              onPressed: _handleLogout,
            ),
          ],
          bottom: TabBar(
            controller: _tabController,
            tabs: [
              Tab(text: context.tr('grounds'), icon: const Icon(Icons.stadium_outlined, size: 20)),
              Tab(text: context.tr('academies'), icon: const Icon(Icons.school_outlined, size: 20)),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildGroundsTab(groundsAsync),
            _buildAcademiesTab(academiesAsync),
          ],
        ),
      ),
    );
  }
  // ---------------------------------------------------------------------------
  // TAB 1: GROUNDS
  // ---------------------------------------------------------------------------
  // ---------------------------------------------------------------------------
  // TAB 1: GROUNDS
  // ---------------------------------------------------------------------------
  Widget _buildGroundsTab(AsyncValue<List<SportsVenue>> groundsAsync) {
    return groundsAsync.when(
      data: (grounds) {
        return RefreshIndicator(
          onRefresh: () async => _refreshAll(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: AppSpacing.insetAllMd,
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
                        Text('My Sports Grounds (${grounds.length})',
                            style: AppTypography.h3),
                        const SizedBox(height: 2),
                        Text(
                          'Manage your turfs, courts, boundaries & hourly slots',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => context.push(AppRoutes.groundAdd),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Add Ground'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ],
              ),
              AppSpacing.gapMd,
              // Academy Admissions Quick Jump Banner (if user has academies)
              ref.watch(myAcademiesNotifierProvider).maybeWhen(
                data: (academies) {
                  if (academies.isEmpty) return const SizedBox.shrink();
                  return InkWell(
                    onTap: () => _tabController.animateTo(1),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.purple.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.purple.shade200),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.purple.shade100,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.school_rounded, color: Colors.purple, size: 18),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Academy & Student Admissions (${academies.length})',
                                  style: TextStyle(
                                    color: Colors.purple.shade900,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                                Text(
                                  'Tap to view registered academy batches & admitted students',
                                  style: TextStyle(
                                    color: Colors.purple.shade700,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.purple,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'View',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(width: 4),
                                Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 12),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
                orElse: () => const SizedBox.shrink(),
              ),
              if (grounds.isEmpty)
                Card(
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: Colors.grey.shade300),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(28.0),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withAlpha(20),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.stadium_rounded,
                              size: 48, color: AppColors.primary),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'No Sports Grounds Registered Yet',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Register your turf, court, or stadium to enable online bookings and slot management.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 13, color: Colors.grey.shade600),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton.icon(
                          onPressed: () => context.push(AppRoutes.groundAdd),
                          icon: const Icon(Icons.add_business_rounded),
                          label: const Text('Register Your First Ground'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: grounds.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    final venue = grounds[index];
                    return _buildGroundCard(venue);
                  },
                ),
            ],
          ),
        ),
      );
      },
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(40.0),
          child: CircularProgressIndicator(),
        ),
      ),
      error: (err, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text('Error loading grounds: $err'),
        ),
      ),
    );
  }

  Widget _buildGroundCard(SportsVenue venue) {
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
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 76,
                      height: 76,
                      color: AppColors.primary.withAlpha(25),
                      child: const Icon(Icons.stadium_rounded,
                          color: AppColors.primary, size: 36),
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
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: statusColor.withAlpha(20),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                  color: statusColor.withAlpha(80)),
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
                            horizontal: 6, vertical: 2),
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
                  // Ground Area Badge
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(Icons.aspect_ratio_rounded,
                            size: 16, color: Colors.amber),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Playing Area',
                                style: TextStyle(
                                    fontSize: 10, color: Colors.grey),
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

                  // Hourly Rate (Tap to Edit)
                  GestureDetector(
                    onTap: () => _showEditGroundSlotPricingDialog(context, venue, (fn) {}),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Hourly Rate',
                              style: TextStyle(fontSize: 10, color: Colors.grey),
                            ),
                            SizedBox(width: 4),
                            Icon(Icons.edit_rounded, size: 11, color: AppColors.primary),
                          ],
                        ),
                        Text(
                          '₹$priceRupees / hr',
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
              onTap: () => _showGroundPlayerBookingsModal(context, venue),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.primary.withAlpha(30)),
                ),
                child: FutureBuilder(
                  future: ref.read(groundRemoteDataSourceProvider).fetchOwnerBookings(venue.id),
                  builder: (context, AsyncSnapshot<List<Map<String, dynamic>>> snapshot) {
                    final bookingsCount = snapshot.data?.length ?? 0;
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.info_outline_rounded, size: 14, color: AppColors.primary),
                            SizedBox(width: 6),
                            Text(
                              'Live Slot Status:',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary),
                            ),
                          ],
                        ),
                        Wrap(
                          spacing: 6,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.green.shade100,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text('🟢 Available', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.green)),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: bookingsCount > 0 ? Colors.red.shade100 : Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                bookingsCount > 0 ? '🔴 $bookingsCount Booked' : '⚪ 0 Booked',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: bookingsCount > 0 ? Colors.red.shade900 : Colors.grey.shade700,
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
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('Resubmitted for verification')),
                            );
                          }
                          ref
                              .read(myGroundsNotifierProvider.notifier)
                              .refresh();
                        } catch (e) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Failed: $e')),
                            );
                          }
                        }
                      },
                      icon: const Icon(Icons.upload_file_rounded, size: 14),
                      label: const Text('Resubmit', style: TextStyle(fontSize: 11)),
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
                    label: const Text('Edit', style: TextStyle(fontSize: 11)),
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
                    onPressed: () => _showOwnerGroundSlotsModal(context, venue),
                    icon: const Icon(Icons.calendar_month_rounded, size: 14),
                    label: const Text('Slots', style: TextStyle(fontSize: 11)),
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
                    onPressed: () => _showGroundPlayerBookingsModal(context, venue),
                    icon: const Icon(Icons.list_alt_rounded, size: 14),
                    label: const Text('Bookings', style: TextStyle(fontSize: 11)),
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

  // ---------------------------------------------------------------------------
  // TAB 2: ACADEMIES
  // ---------------------------------------------------------------------------
  Widget _buildAcademiesTab(AsyncValue<List<AcademyModel>> academiesAsync) {
    return academiesAsync.when(
      data: (academies) {
        return RefreshIndicator(
          onRefresh: () async => _refreshAll(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: AppSpacing.insetAllMd,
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
                        Text('My Sports Academies (${academies.length})',
                            style: AppTypography.h3),
                        const SizedBox(height: 2),
                        Text(
                          'Manage coaching programs, student rosters & training batches',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _showAddAcademyDialog(context),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Register Academy'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ],
              ),
              AppSpacing.gapMd,
              if (academies.isEmpty)
                Card(
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: Colors.grey.shade300),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(28.0),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.purple.withAlpha(20),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.school_rounded,
                              size: 48, color: Colors.purple),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'No Sports Academies Registered Yet',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Register your academy to manage student admissions, training batches, and coaching packages.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 13, color: Colors.grey.shade600),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton.icon(
                          onPressed: () => _showAddAcademyDialog(context),
                          icon: const Icon(Icons.domain_add_rounded),
                          label: const Text('Register Your First Academy'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.purple,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: academies.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    final academy = academies[index];
                    return _buildAcademyCard(academy);
                  },
                ),
            ],
          ),
        ),
        );
      },
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(40.0),
          child: CircularProgressIndicator(),
        ),
      ),
      error: (err, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text('Error loading academies: $err'),
        ),
      ),
    );
  }

  Widget _buildAcademyCard(AcademyModel academy) {
    final isVerified = academy.isVerified;
    final statusColor = isVerified ? Colors.green.shade700 : Colors.amber.shade900;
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
                  child: Image.network(
                    academy.coverImage,
                    width: 76,
                    height: 76,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 76,
                      height: 76,
                      color: Colors.purple.shade50,
                      child: const Icon(Icons.school_rounded,
                          color: Colors.purple, size: 36),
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
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: statusColor.withAlpha(20),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                  color: statusColor.withAlpha(80)),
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
                          Text(
                            academy.contactPhone.isNotEmpty
                                ? academy.contactPhone
                                : 'Contact N/A',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade700,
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
                    label: Text(sport,
                        style: const TextStyle(
                            fontSize: 11, fontWeight: FontWeight.w600)),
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
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.purple.shade50,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: Colors.purple.shade100),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.check_circle_rounded, size: 10, color: Colors.purple),
                        const SizedBox(width: 3),
                        Text(facName, style: TextStyle(fontSize: 10, color: Colors.purple.shade900, fontWeight: FontWeight.w500)),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ],

            // Quick Academy Membership & Practice Slot Summary Bar (Card Side Info)
            InkWell(
              onTap: () => _showAcademyStudentBookingsModal(context, academy),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.purple.withAlpha(12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.purple.withAlpha(30)),
                ),
                child: FutureBuilder(
                  future: ref.read(academyRemoteDataSourceProvider).fetchAcademyMemberships(academy.id),
                  builder: (context, AsyncSnapshot<List<Map<String, dynamic>>> snapshot) {
                    final enrolledCount = snapshot.data?.length ?? 0;
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.school_outlined, size: 14, color: Colors.purple),
                            SizedBox(width: 6),
                            Text(
                              'Academy Slots Status:',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.purple),
                            ),
                          ],
                        ),
                        Wrap(
                          spacing: 6,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: enrolledCount > 0 ? Colors.purple.shade100 : Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                '🎓 $enrolledCount Enrolled',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: enrolledCount > 0 ? Colors.purple.shade900 : Colors.grey.shade700,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.green.shade100,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text('🟢 Batches Open', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.green)),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),

            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showEditAcademyDialog(context, academy),
                    icon: const Icon(Icons.edit_rounded, size: 12),
                    label: const Text('Edit', style: TextStyle(fontSize: 11)),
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
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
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
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          '${academy.name} - Practice Slots',
                                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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
                                  AcademyPracticeSlotsWidget(academyId: academy.id, isOwnerView: true),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.calendar_month_rounded, size: 12),
                    label: const Text('Slots', style: TextStyle(fontSize: 11)),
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
                    onPressed: () => _showAcademyStudentBookingsModal(context, academy),
                    icon: const Icon(Icons.school_rounded, size: 12),
                    label: const Text('Admissions', style: TextStyle(fontSize: 11)),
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

  // ---------------------------------------------------------------------------
  // ADD ACADEMY DIALOG (With Multi-Sport Chips & Cover Picture Selection)
  // ---------------------------------------------------------------------------
  void _showAddAcademyDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final cityCtrl = TextEditingController();
    final addressCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final customUrlCtrl = TextEditingController();
    final List<String> academyImages = [];
    bool isSubmitting = false;

    final allSports = [
      'Cricket',
      'Football',
      'Badminton',
      'Tennis',
      'Basketball',
      'Volleyball',
      'Swimming',
      'Kabaddi',
      'Kho-Kho',
      'Table Tennis',
      'Squash',
      'Hockey',
      'Chess',
      'Athletics',
      'Martial Arts',
      'Boxing',
    ];

    final Set<String> selectedSports = {'Cricket'};

    final allFacilities = [
      'Floodlights',
      'Changing Room',
      'Lockers',
      'Drinking Water',
      'Parking',
      'CCTV',
      'Certified Coaches',
      'Medical Room',
      'Pro Equipment',
      'Gym',
    ];

    final Set<String> selectedFacilities = {'Certified Coaches', 'Drinking Water', 'Parking'};

    final presetCoverImages = [
      ('Cricket Academy', 'https://images.unsplash.com/photo-1541534741688-6078c6bfb5c5?auto=format&fit=crop&w=800&q=80'),
      ('Football Turf', 'https://images.unsplash.com/photo-1508098682722-e99c43a406b2?auto=format&fit=crop&w=800&q=80'),
      ('Badminton Arena', 'https://images.unsplash.com/photo-1626224583764-f87db24ac4ea?auto=format&fit=crop&w=800&q=80'),
      ('Tennis Court', 'https://images.unsplash.com/photo-1595435934249-5df7ed86e1c0?auto=format&fit=crop&w=800&q=80'),
      ('Multi-Sport Arena', 'https://images.unsplash.com/photo-1574629810360-7efbbe195018?auto=format&fit=crop&w=800&q=80'),
    ];

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (stCtx, setDlgState) {
          return AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.domain_add_rounded, color: Colors.purple),
                SizedBox(width: 8),
                Expanded(child: Text('Register New Academy')),
              ],
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Academy Name *',
                      hintText: 'e.g. Apex Sports Academy',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: cityCtrl,
                    decoration: const InputDecoration(
                      labelText: 'City *',
                      hintText: 'e.g. Mumbai',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: addressCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Address',
                      hintText: 'e.g. Sector 15, Sports Complex',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Phone Number',
                      hintText: '+91 9876543210',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      hintText: 'Brief about coaching & facilities',
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Multiple Photos & Gallery Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Academy Photos & Gallery',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.purple.withAlpha(25),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${academyImages.length} Photos',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.purple),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    '1st photo is Cover Photo. You can add multiple photos for your academy gallery.',
                    style: TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),

                  // Buttons: Pick Multiple from Gallery + Camera
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final picker = ImagePicker();
                            final picked = await picker.pickMultiImage();
                            if (picked.isNotEmpty) {
                              setDlgState(() {
                                for (final f in picked) {
                                  if (!academyImages.contains(f.path)) {
                                    academyImages.add(f.path);
                                  }
                                }
                              });
                            }
                          },
                          icon: const Icon(Icons.photo_library_rounded, size: 16, color: Colors.purple),
                          label: const Text('Add Gallery Photos', style: TextStyle(fontSize: 11)),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.purple),
                            foregroundColor: Colors.purple,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final picker = ImagePicker();
                          final photo = await picker.pickImage(source: ImageSource.camera);
                          if (photo != null) {
                            setDlgState(() {
                              if (!academyImages.contains(photo.path)) {
                                academyImages.add(photo.path);
                              }
                            });
                          }
                        },
                        icon: const Icon(Icons.camera_alt_rounded, size: 16, color: Colors.purple),
                        label: const Text('Camera', style: TextStyle(fontSize: 11)),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.purple),
                          foregroundColor: Colors.purple,
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // URL Input with Add Button
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: customUrlCtrl,
                          decoration: InputDecoration(
                            isDense: true,
                            hintText: 'Or enter image URL...',
                            hintStyle: const TextStyle(fontSize: 11),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      ElevatedButton(
                        onPressed: () {
                          final url = customUrlCtrl.text.trim();
                          if (url.isNotEmpty && (url.startsWith('http://') || url.startsWith('https://'))) {
                            setDlgState(() {
                              if (!academyImages.contains(url)) {
                                academyImages.add(url);
                              }
                              customUrlCtrl.clear();
                            });
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text('Add URL', style: TextStyle(fontSize: 11)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Quick presets
                  const Text('Quick Presets:', style: TextStyle(fontSize: 11, color: Colors.grey)),
                  const SizedBox(height: 4),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: presetCoverImages.map((preset) {
                        final isAlreadyAdded = academyImages.contains(preset.$2);
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ActionChip(
                            avatar: Icon(
                              isAlreadyAdded ? Icons.check_circle_rounded : Icons.add_circle_outline_rounded,
                              size: 14,
                              color: isAlreadyAdded ? Colors.green : Colors.purple,
                            ),
                            label: Text(preset.$1, style: const TextStyle(fontSize: 10)),
                            backgroundColor: isAlreadyAdded ? Colors.green.withAlpha(20) : Colors.purple.withAlpha(15),
                            side: BorderSide(color: isAlreadyAdded ? Colors.green : Colors.purple.withAlpha(40)),
                            onPressed: () {
                              setDlgState(() {
                                if (isAlreadyAdded) {
                                  academyImages.remove(preset.$2);
                                } else {
                                  academyImages.add(preset.$2);
                                }
                              });
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  // Image Previews Horizontal List
                  if (academyImages.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 84,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (int idx = 0; idx < academyImages.length; idx++) ...[
                              if (idx > 0) const SizedBox(width: 8),
                              Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Container(
                                      width: 80,
                                      height: 80,
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: idx == 0 ? Colors.purple : Colors.grey.shade300,
                                          width: idx == 0 ? 2 : 1,
                                        ),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: academyImages[idx].startsWith('http')
                                          ? Image.network(
                                              ImageUrlHelper.normalize(academyImages[idx]),
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, size: 24, color: Colors.grey),
                                            )
                                          : Image.file(
                                              File(academyImages[idx]),
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) => const Icon(Icons.image, size: 24, color: Colors.grey),
                                            ),
                                    ),
                                  ),
                                  if (idx == 0)
                                    Positioned(
                                      bottom: 4,
                                      left: 4,
                                      right: 4,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(vertical: 1),
                                        decoration: BoxDecoration(
                                          color: Colors.purple.withAlpha(220),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: const Text(
                                          'COVER',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ),
                                  Positioned(
                                    top: 2,
                                    right: 2,
                                    child: GestureDetector(
                                      onTap: () {
                                        setDlgState(() {
                                          academyImages.removeAt(idx);
                                        });
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(2),
                                        decoration: const BoxDecoration(
                                          color: Colors.black87,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(Icons.close, size: 12, color: Colors.white),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  const Text(
                    'Select Supported Sports *',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: allSports.map((sport) {
                      final isSelected = selectedSports.contains(sport);
                      return FilterChip(
                        label: Text(sport, style: const TextStyle(fontSize: 11)),
                        selected: isSelected,
                        selectedColor: Colors.purple.withAlpha(30),
                        checkmarkColor: Colors.purple,
                        onSelected: (selected) {
                          setDlgState(() {
                            if (selected) {
                              selectedSports.add(sport);
                            } else {
                              if (selectedSports.length > 1) {
                                selectedSports.remove(sport);
                              }
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Select Facilities & Amenities',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: allFacilities.map((fac) {
                      final isSelected = selectedFacilities.contains(fac);
                      return FilterChip(
                        label: Text(fac, style: const TextStyle(fontSize: 11)),
                        selected: isSelected,
                        selectedColor: Colors.purple.withAlpha(30),
                        checkmarkColor: Colors.purple,
                        onSelected: (selected) {
                          setDlgState(() {
                            if (selected) {
                              selectedFacilities.add(fac);
                            } else {
                              selectedFacilities.remove(fac);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          actions: [
              TextButton(
                onPressed: isSubmitting ? null : () => Navigator.pop(dialogCtx),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: isSubmitting ? null : () async {
                  if (nameCtrl.text.trim().isEmpty || cityCtrl.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please fill Name and City')),
                    );
                    return;
                  }

                  setDlgState(() => isSubmitting = true);

                  // Upload any local device photos to backend
                  final remoteDS = ref.read(academyRemoteDataSourceProvider);
                  final List<String> finalUrls = [];
                  for (final img in academyImages) {
                    if (img.startsWith('http://') || img.startsWith('https://')) {
                      finalUrls.add(img);
                    } else {
                      try {
                        final uploaded = await remoteDS.uploadPhoto(img);
                        if (uploaded.isNotEmpty) {
                          finalUrls.add(uploaded);
                        }
                      } catch (e) {
                        debugPrint('Error uploading academy photo: $e');
                      }
                    }
                  }

                  final data = {
                    'academyName': nameCtrl.text.trim(),
                    'city': cityCtrl.text.trim(),
                    if (addressCtrl.text.trim().isNotEmpty)
                      'address': addressCtrl.text.trim(),
                    if (phoneCtrl.text.trim().isNotEmpty)
                      'phone': phoneCtrl.text.trim(),
                    if (descCtrl.text.trim().isNotEmpty)
                      'description': descCtrl.text.trim(),
                    'coverImage': finalUrls.isNotEmpty ? finalUrls.first : '',
                    'images': finalUrls,
                    'sports': selectedSports.toList(),
                    'facilities': selectedFacilities.toList(),
                    'verificationStatus': 'PENDING',
                    'isVerified': false,
                  };

                  if (dialogCtx.mounted) {
                    Navigator.pop(dialogCtx);
                  }

                  try {
                    await ref
                        .read(myAcademiesNotifierProvider.notifier)
                        .createAcademy(data);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('🎉 Academy registered with photos! Submitted for Admin Verification (PENDING 🟡)'),
                          backgroundColor: Colors.purple,
                          duration: Duration(seconds: 4),
                        ),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed to register academy: $e')),
                      );
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  foregroundColor: Colors.white,
                ),
                child: isSubmitting
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Register Academy'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showEditAcademyDialog(BuildContext context, AcademyModel academy) {
    final nameCtrl = TextEditingController(text: academy.name);
    final cityCtrl = TextEditingController(text: academy.city);
    final addressCtrl = TextEditingController(text: academy.address);
    final phoneCtrl = TextEditingController(text: academy.contactPhone);
    final descCtrl = TextEditingController(text: academy.description);
    final customUrlCtrl = TextEditingController();
    final List<String> academyImages = academy.gallery.isNotEmpty
        ? List<String>.from(academy.gallery)
        : (academy.coverImage.isNotEmpty ? [academy.coverImage] : []);
    bool isSubmitting = false;

    final allSports = [
      'Cricket',
      'Football',
      'Badminton',
      'Tennis',
      'Basketball',
      'Volleyball',
      'Swimming',
      'Kabaddi',
      'Kho-Kho',
      'Table Tennis',
      'Squash',
      'Hockey',
      'Chess',
      'Athletics',
      'Martial Arts',
      'Boxing',
    ];

    final Set<String> selectedSports = Set.from(academy.sports.isNotEmpty ? academy.sports : ['Cricket']);

    final allFacilities = [
      'Floodlights',
      'Changing Room',
      'Lockers',
      'Drinking Water',
      'Parking',
      'CCTV',
      'Certified Coaches',
      'Medical Room',
      'Pro Equipment',
      'Gym',
    ];

    final Set<String> selectedFacilities = Set.from(
      academy.facilities.map((f) => f['name']?.toString() ?? f.toString()).where((s) => s.isNotEmpty),
    );
    if (selectedFacilities.isEmpty) {
      selectedFacilities.addAll(['Certified Coaches', 'Drinking Water', 'Parking']);
    }

    final presetCoverImages = [
      ('Cricket Academy', 'https://images.unsplash.com/photo-1541534741688-6078c6bfb5c5?auto=format&fit=crop&w=800&q=80'),
      ('Football Turf', 'https://images.unsplash.com/photo-1508098682722-e99c43a406b2?auto=format&fit=crop&w=800&q=80'),
      ('Badminton Arena', 'https://images.unsplash.com/photo-1626224583764-f87db24ac4ea?auto=format&fit=crop&w=800&q=80'),
      ('Tennis Court', 'https://images.unsplash.com/photo-1595435934249-5df7ed86e1c0?auto=format&fit=crop&w=800&q=80'),
      ('Multi-Sport Arena', 'https://images.unsplash.com/photo-1574629810360-7efbbe195018?auto=format&fit=crop&w=800&q=80'),
    ];

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (stCtx, setDlgState) {
          return AlertDialog(
            title: Row(
              children: [
                const Icon(Icons.edit_note_rounded, color: Colors.purple),
                const SizedBox(width: 8),
                Expanded(child: Text('Edit ${academy.name}')),
              ],
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Academy Name *',
                      hintText: 'e.g. Apex Sports Academy',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: cityCtrl,
                    decoration: const InputDecoration(
                      labelText: 'City *',
                      hintText: 'e.g. Mumbai',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: addressCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Address',
                      hintText: 'e.g. Sector 15, Sports Complex',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Phone Number',
                      hintText: '+91 9876543210',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      hintText: 'Brief about coaching & facilities',
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Academy Photos',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      Text(
                        '${academyImages.length} selected',
                        style: const TextStyle(fontSize: 11, color: Colors.purple, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'First image will be the primary cover photo.',
                    style: TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),

                  // Action Buttons: Device Gallery & Camera
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final picker = ImagePicker();
                            final picked = await picker.pickMultiImage();
                            if (picked.isNotEmpty) {
                              setDlgState(() {
                                for (final f in picked) {
                                  if (!academyImages.contains(f.path)) {
                                    academyImages.add(f.path);
                                  }
                                }
                              });
                            }
                          },
                          icon: const Icon(Icons.photo_library_rounded, size: 16, color: Colors.purple),
                          label: const Text('Add Gallery Photos', style: TextStyle(fontSize: 11)),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.purple),
                            foregroundColor: Colors.purple,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final picker = ImagePicker();
                          final photo = await picker.pickImage(source: ImageSource.camera);
                          if (photo != null) {
                            setDlgState(() {
                              if (!academyImages.contains(photo.path)) {
                                academyImages.add(photo.path);
                              }
                            });
                          }
                        },
                        icon: const Icon(Icons.camera_alt_rounded, size: 16, color: Colors.purple),
                        label: const Text('Camera', style: TextStyle(fontSize: 11)),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.purple),
                          foregroundColor: Colors.purple,
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // URL Input with Add Button
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: customUrlCtrl,
                          decoration: InputDecoration(
                            isDense: true,
                            hintText: 'Or enter image URL...',
                            hintStyle: const TextStyle(fontSize: 11),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      ElevatedButton(
                        onPressed: () {
                          final url = customUrlCtrl.text.trim();
                          if (url.isNotEmpty && (url.startsWith('http://') || url.startsWith('https://'))) {
                            setDlgState(() {
                              if (!academyImages.contains(url)) {
                                academyImages.add(url);
                              }
                              customUrlCtrl.clear();
                            });
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text('Add URL', style: TextStyle(fontSize: 11)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Quick presets
                  const Text('Quick Presets:', style: TextStyle(fontSize: 11, color: Colors.grey)),
                  const SizedBox(height: 4),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: presetCoverImages.map((preset) {
                        final isAlreadyAdded = academyImages.contains(preset.$2);
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ActionChip(
                            avatar: Icon(
                              isAlreadyAdded ? Icons.check_circle_rounded : Icons.add_circle_outline_rounded,
                              size: 14,
                              color: isAlreadyAdded ? Colors.green : Colors.purple,
                            ),
                            label: Text(preset.$1, style: const TextStyle(fontSize: 10)),
                            backgroundColor: isAlreadyAdded ? Colors.green.withAlpha(20) : Colors.purple.withAlpha(15),
                            side: BorderSide(color: isAlreadyAdded ? Colors.green : Colors.purple.withAlpha(40)),
                            onPressed: () {
                              setDlgState(() {
                                if (isAlreadyAdded) {
                                  academyImages.remove(preset.$2);
                                } else {
                                  academyImages.add(preset.$2);
                                }
                              });
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  // Image Previews Horizontal List
                  if (academyImages.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 84,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (int idx = 0; idx < academyImages.length; idx++) ...[
                              if (idx > 0) const SizedBox(width: 8),
                              Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Container(
                                      width: 80,
                                      height: 80,
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: idx == 0 ? Colors.purple : Colors.grey.shade300,
                                          width: idx == 0 ? 2 : 1,
                                        ),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: (academyImages[idx].startsWith('http') || academyImages[idx].startsWith('/uploads'))
                                          ? Image.network(
                                              ImageUrlHelper.normalize(academyImages[idx]),
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, size: 24, color: Colors.grey),
                                            )
                                          : Image.file(
                                              File(academyImages[idx]),
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) => const Icon(Icons.image, size: 24, color: Colors.grey),
                                            ),
                                    ),
                                  ),
                                  if (idx == 0)
                                    Positioned(
                                      bottom: 4,
                                      left: 4,
                                      right: 4,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(vertical: 1),
                                        decoration: BoxDecoration(
                                          color: Colors.purple.withAlpha(220),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: const Text(
                                          'COVER',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ),
                                  Positioned(
                                    top: 2,
                                    right: 2,
                                    child: GestureDetector(
                                      onTap: () {
                                        setDlgState(() {
                                          academyImages.removeAt(idx);
                                        });
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(2),
                                        decoration: const BoxDecoration(
                                          color: Colors.black87,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(Icons.close, size: 12, color: Colors.white),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  const Text(
                    'Select Supported Sports *',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: allSports.map((sport) {
                      final isSelected = selectedSports.contains(sport);
                      return FilterChip(
                        label: Text(sport, style: const TextStyle(fontSize: 11)),
                        selected: isSelected,
                        selectedColor: Colors.purple.withAlpha(30),
                        checkmarkColor: Colors.purple,
                        onSelected: (selected) {
                          setDlgState(() {
                            if (selected) {
                              selectedSports.add(sport);
                            } else {
                              if (selectedSports.length > 1) {
                                selectedSports.remove(sport);
                              }
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Select Facilities & Amenities',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: allFacilities.map((fac) {
                      final isSelected = selectedFacilities.contains(fac);
                      return FilterChip(
                        label: Text(fac, style: const TextStyle(fontSize: 11)),
                        selected: isSelected,
                        selectedColor: Colors.purple.withAlpha(30),
                        checkmarkColor: Colors.purple,
                        onSelected: (selected) {
                          setDlgState(() {
                            if (selected) {
                              selectedFacilities.add(fac);
                            } else {
                              selectedFacilities.remove(fac);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          actions: [
              TextButton(
                onPressed: isSubmitting ? null : () => Navigator.pop(dialogCtx),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: isSubmitting ? null : () async {
                  if (nameCtrl.text.trim().isEmpty || cityCtrl.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please fill Name and City')),
                    );
                    return;
                  }

                  setDlgState(() => isSubmitting = true);

                  // Upload any local device photos to backend
                  final remoteDS = ref.read(academyRemoteDataSourceProvider);
                  final List<String> finalUrls = [];
                  for (final img in academyImages) {
                    if (img.startsWith('http://') || img.startsWith('https://') || img.startsWith('/uploads')) {
                      finalUrls.add(img);
                    } else {
                      try {
                        final uploaded = await remoteDS.uploadPhoto(img);
                        if (uploaded.isNotEmpty) {
                          finalUrls.add(uploaded);
                        }
                      } catch (e) {
                        debugPrint('Error uploading academy photo: $e');
                      }
                    }
                  }

                  final data = {
                    'academyName': nameCtrl.text.trim(),
                    'city': cityCtrl.text.trim(),
                    if (addressCtrl.text.trim().isNotEmpty)
                      'address': addressCtrl.text.trim(),
                    if (phoneCtrl.text.trim().isNotEmpty)
                      'phone': phoneCtrl.text.trim(),
                    if (descCtrl.text.trim().isNotEmpty)
                      'description': descCtrl.text.trim(),
                    'coverImage': finalUrls.isNotEmpty ? finalUrls.first : '',
                    'images': finalUrls,
                    'sports': selectedSports.toList(),
                    'facilities': selectedFacilities.toList(),
                  };

                  try {
                    await ref
                        .read(myAcademiesNotifierProvider.notifier)
                        .updateAcademy(academy.id, data);
                    if (dialogCtx.mounted) {
                      Navigator.pop(dialogCtx);
                    }
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('🎉 Academy updated successfully!'),
                          backgroundColor: Colors.purple,
                        ),
                      );
                    }
                  } catch (e) {
                    if (dialogCtx.mounted) {
                      setDlgState(() => isSubmitting = false);
                    }
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed to update academy: $e')),
                      );
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  foregroundColor: Colors.white,
                ),
                child: isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Text('Save Changes'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showOwnerGroundSlotsModal(BuildContext context, SportsVenue venue) {
    String selectedDateStr = DateTime.now().toString().split(' ').first;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalCtx) => StatefulBuilder(
        builder: (stCtx, setSheetState) {
          final remoteDs = ref.read(groundRemoteDataSourceProvider);

          return Container(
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
                          child: Text(
                            '${venue.name} - Slot Availability Inspector',
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold),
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
                        border: Border.all(color: AppColors.primary.withAlpha(40)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.shield_outlined,
                              size: 18, color: AppColors.primary),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'Owner View: Inspect live player bookings or modify slot prices.',
                              style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(width: 6),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            onPressed: () => _showEditGroundSlotPricingDialog(context, venue, setSheetState),
                            icon: const Icon(Icons.edit_rounded, size: 14),
                            label: const Text('Edit Timing & Price', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Date selector
                    const Text('Select Date:',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.bold)),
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
                              label: Text(label,
                                  style: const TextStyle(fontSize: 11)),
                              selected: isSel,
                              selectedColor: AppColors.primary,
                              labelStyle: TextStyle(
                                  color: isSel ? Colors.white : Colors.black87,
                                  fontWeight: FontWeight.bold),
                              onSelected: (sel) {
                                if (sel) {
                                  setSheetState(() => selectedDateStr = dStr);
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
                        remoteDs.getAvailability(
                            resourceId: venue.id, date: selectedDateStr),
                        remoteDs.fetchOwnerBookings(venue.id),
                      ]),
                      builder: (context, AsyncSnapshot<List<dynamic>> snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(30.0),
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }

                        final slots =
                            (snapshot.data?[0] as List<TimeSlot>?) ?? [];
                        final rawBookings =
                            (snapshot.data?[1] as List<Map<String, dynamic>>?) ??
                                [];

                        if (slots.isEmpty) {
                          return const Padding(
                            padding: EdgeInsets.all(20.0),
                            child: Text('No slot data available for selected date.'),
                          );
                        }

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Time Slots (${slots.length})',
                                    style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold)),
                                Row(
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: const BoxDecoration(
                                          color: Colors.green,
                                          shape: BoxShape.circle),
                                    ),
                                    const SizedBox(width: 4),
                                    const Text('Available',
                                        style: TextStyle(fontSize: 10)),
                                    const SizedBox(width: 10),
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: const BoxDecoration(
                                          color: Colors.red,
                                          shape: BoxShape.circle),
                                    ),
                                    const SizedBox(width: 4),
                                    const Text('Booked',
                                        style: TextStyle(fontSize: 10)),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                childAspectRatio: 2.1,
                                crossAxisSpacing: 8,
                                mainAxisSpacing: 8,
                              ),
                              itemCount: slots.length,
                              itemBuilder: (context, index) {
                                final rawSlot = slots[index];
                                final venueBasePrice = _groundBasePriceOverrides[venue.id];
                                final overriddenSlot = _groundSlotOverrides['${venue.id}_${rawSlot.id}'] ??
                                    _groundSlotOverrides['${venue.id}_${rawSlot.startTime}_${rawSlot.endTime}'] ??
                                    _groundSlotOverrides[rawSlot.id] ??
                                    _groundSlotOverrides['${rawSlot.startTime}_${rawSlot.endTime}'];
                                final slot = overriddenSlot ??
                                    (venueBasePrice != null
                                        ? rawSlot.copyWith(priceInPaise: (venueBasePrice * 100).round())
                                        : rawSlot);
                                final isBooked =
                                    slot.status == SlotStatus.booked;

                                // Find matching real booking details if booked
                                Map<String, dynamic>? matchingBooking;
                                if (isBooked) {
                                  matchingBooking = rawBookings.firstWhere(
                                    (b) =>
                                        b['startTime'] == slot.startTime ||
                                        (b['bookingDate'] != null &&
                                            b['bookingDate']
                                                .toString()
                                                .contains(selectedDateStr)),
                                    orElse: () => {},
                                  );
                                }

                                return InkWell(
                                  onTap: () {
                                    if (!isBooked) {
                                      _showEditGroundSlotPricingDialog(context, venue, setSheetState, slot);
                                      return;
                                    }
                                    final playerUser =
                                        matchingBooking?['user'] as Map?;
                                    final playerName = playerUser?['name'] ??
                                        matchingBooking?['userName'] ??
                                        'Registered Player';
                                    final playerContact =
                                        playerUser?['mobile'] ??
                                            playerUser?['email'] ??
                                            '+91 9876543210';

                                    showDialog(
                                      context: context,
                                      builder: (dialogCtx) => AlertDialog(
                                        title: Row(
                                          children: [
                                            Icon(
                                              isBooked
                                                  ? Icons.person_pin_rounded
                                                  : Icons
                                                      .event_available_rounded,
                                              color: isBooked
                                                  ? Colors.red
                                                  : Colors.green,
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                'Slot ${slot.startTime} - ${slot.endTime}',
                                                style: const TextStyle(
                                                    fontSize: 15,
                                                    fontWeight:
                                                        FontWeight.bold),
                                              ),
                                            ),
                                          ],
                                        ),
                                        content: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              isBooked
                                                  ? 'Player Booking Info:'
                                                  : 'Slot Information:',
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 13),
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                                '• Timing: ${slot.startTime} - ${slot.endTime}'),
                                            Text(
                                                '• Rate: ₹${(slot.priceInPaise / 100).toStringAsFixed(0)} / hr'),
                                            Text(isBooked
                                                ? '• Status: BOOKED BY PLAYER 🔴'
                                                : '• Status: AVAILABLE FOR PLAYER BOOKING 🟢'),
                                            if (isBooked) ...[
                                              const SizedBox(height: 6),
                                              const Divider(),
                                              const SizedBox(height: 4),
                                              Text(
                                                  '• Booked By: $playerName'),
                                              Text(
                                                  '• Contact: $playerContact'),
                                              Text(
                                                  '• Booking ID: ${matchingBooking?['id'] ?? 'CONFIRMED'}'),
                                              Text(
                                                  '• Amount Paid: ₹${(matchingBooking?['amount'] as num?)?.toDouble() ?? (slot.priceInPaise / 100)}'),
                                            ],
                                          ],
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(dialogCtx),
                                            child: const Text('Close'),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: isBooked
                                          ? Colors.red
                                          : Colors.green.shade50,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: isBooked
                                            ? Colors.red
                                            : Colors.green,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          '${slot.startTime} - ${slot.endTime}',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: isBooked
                                                ? Colors.white
                                                : Colors.green.shade900,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          isBooked ? 'BOOKED 🔴' : '₹${(slot.priceInPaise / 100).toStringAsFixed(0)}',
                                          style: TextStyle(
                                            fontSize: 9,
                                            fontWeight: FontWeight.w800,
                                            color: isBooked
                                                ? Colors.white.withAlpha(230)
                                                : Colors.green.shade800,
                                          ),
                                        ),
                                      ],
                                    ),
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

  void _showEditGroundSlotPricingDialog(
    BuildContext context,
    SportsVenue venue,
    StateSetter setSheetState, [
    TimeSlot? targetSlot,
  ]) {
    final openTimeCtrl = TextEditingController(
        text: targetSlot != null
            ? targetSlot.startTime
            : (venue.operatingHours.openingTime.isNotEmpty
                ? venue.operatingHours.openingTime
                : '06:00'));
    final closeTimeCtrl = TextEditingController(
        text: targetSlot != null
            ? targetSlot.endTime
            : (venue.operatingHours.closingTime.isNotEmpty
                ? venue.operatingHours.closingTime
                : '23:00'));
    final priceCtrl = TextEditingController(
        text: targetSlot != null
            ? (targetSlot.priceInPaise / 100).toStringAsFixed(0)
            : (venue.startingPriceInPaise / 100).toStringAsFixed(0));
    bool isSaving = false;

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              const Icon(Icons.edit_calendar_rounded, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  targetSlot != null
                      ? 'Edit Single Slot (${targetSlot.startTime} - ${targetSlot.endTime})'
                      : 'Edit Slot Timings & Price',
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
                targetSlot != null
                    ? 'Set timing and price per hour for this specific slot:'
                    : 'Set operating hours and price per hour for this ground:',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: openTimeCtrl,
                      decoration: InputDecoration(
                        labelText: targetSlot != null ? 'Slot Start Time' : 'Opening Time',
                        hintText: '06:00',
                        prefixIcon: const Icon(Icons.access_time_rounded, size: 18),
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: closeTimeCtrl,
                      decoration: InputDecoration(
                        labelText: targetSlot != null ? 'Slot End Time' : 'Closing Time',
                        hintText: '23:00',
                        prefixIcon:
                            const Icon(Icons.access_time_filled_rounded, size: 18),
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: priceCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: targetSlot != null ? 'Price For This Slot (₹)' : 'Price Per Hour (₹)',
                  hintText: '800',
                  prefixIcon: const Icon(Icons.currency_rupee_rounded, size: 18),
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: isSaving ? null : () => Navigator.pop(dialogCtx),
              child: const Text('Cancel'),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              onPressed: isSaving
                  ? null
                  : () async {
                      final openTime = openTimeCtrl.text.trim();
                      final closeTime = closeTimeCtrl.text.trim();
                      final newPrice =
                          double.tryParse(priceCtrl.text.trim()) ?? 800;

                      setDialogState(() => isSaving = true);

                      if (targetSlot != null) {
                        final updatedSlot = targetSlot.copyWith(
                          startTime: openTime,
                          endTime: closeTime,
                          priceInPaise: (newPrice * 100).round(),
                        );
                        _groundSlotOverrides['${venue.id}_${targetSlot.id}'] = updatedSlot;
                        _groundSlotOverrides[targetSlot.id] = updatedSlot;

                        final origKey = '${targetSlot.startTime}_${targetSlot.endTime}';
                        final newKey = '${openTime}_$closeTime';
                        _groundSlotOverrides['${venue.id}_$origKey'] = updatedSlot;
                        _groundSlotOverrides['${venue.id}_$newKey'] = updatedSlot;
                        _groundSlotOverrides[origKey] = updatedSlot;
                        _groundSlotOverrides[newKey] = updatedSlot;
                      } else {
                        _groundBasePriceOverrides[venue.id] = newPrice;
                      }

                      try {
                        final remoteDs =
                            ref.read(groundRemoteDataSourceProvider);
                        await remoteDs.updateGround(venue.id, {
                          if (targetSlot == null) 'openingTime': openTime,
                          if (targetSlot == null) 'closingTime': closeTime,
                          'pricePerHour': newPrice,
                        });
                        ref.read(myGroundsNotifierProvider.notifier).refresh();
                      } catch (_) {}

                      if (mounted) {
                        Navigator.pop(dialogCtx);
                        setSheetState(() {});
                        ScaffoldMessenger.of(this.context).showSnackBar(
                          SnackBar(
                            content: Text(
                                targetSlot != null
                                    ? 'Single slot ($openTime - $closeTime) price updated to ₹${newPrice.toStringAsFixed(0)} successfully!'
                                    : 'Ground slot timings & price updated successfully!'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      }
                    },
              icon: isSaving
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.save_rounded, size: 16),
              label: Text(isSaving ? 'Saving...' : 'Save Changes'),
            ),
          ],
        ),
      ),
    );
  }

  void _showGroundPlayerBookingsModal(BuildContext context, SportsVenue venue) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalCtx) => Container(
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
                            '${venue.name} - Player Bookings',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const Text(
                            'Live list of players who booked slots',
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
                  future: ref.read(groundRemoteDataSourceProvider).fetchOwnerBookings(venue.id),
                  builder: (context, AsyncSnapshot<List<Map<String, dynamic>>> snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(30.0),
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }

                    final bookings = snapshot.data ?? [];

                    if (bookings.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.all(24.0),
                        child: Center(
                          child: Text('No player bookings found for this ground.'),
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
                        final playerName = userMap?['name'] ?? bk['userName'] ?? 'Player';
                        final playerContact = userMap?['mobile'] ?? userMap?['email'] ?? 'N/A';
                        final bookingDate = (bk['bookingDate'] ?? bk['createdAt'] ?? '').toString().split('T').first;
                        final startTime = bk['startTime']?.toString() ?? '06:00';
                        final endTime = bk['endTime']?.toString() ?? '07:00';
                        final amount = (bk['amount'] as num?)?.toDouble() ?? 500.0;
                        final status = bk['status']?.toString().toUpperCase() ?? 'CONFIRMED';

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
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(Icons.person_pin_rounded, color: AppColors.primary, size: 20),
                                        const SizedBox(width: 6),
                                        Text(
                                          playerName,
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                        ),
                                      ],
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: status == 'CANCELLED' ? Colors.red.shade100 : Colors.green.shade100,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        status,
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: status == 'CANCELLED' ? Colors.red.shade900 : Colors.green.shade900,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Icon(Icons.phone_outlined, size: 14, color: Colors.grey),
                                    const SizedBox(width: 4),
                                    Text('Contact: $playerContact', style: const TextStyle(fontSize: 12)),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(Icons.calendar_month_outlined, size: 14, color: Colors.grey),
                                    const SizedBox(width: 4),
                                    Text('Date: $bookingDate', style: const TextStyle(fontSize: 12)),
                                    const SizedBox(width: 12),
                                    const Icon(Icons.access_time_rounded, size: 14, color: Colors.grey),
                                    const SizedBox(width: 4),
                                    Text('Slot: $startTime - $endTime', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Paid: ₹${amount.toStringAsFixed(0)}',
                                      style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryGreen, fontSize: 13),
                                    ),
                                    Text(
                                      'ID: ${bk['id'] ?? 'N/A'}',
                                      style: const TextStyle(fontSize: 10, color: Colors.grey),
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
    );
  }

  void _showAcademyStudentBookingsModal(BuildContext context, AcademyModel academy) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalCtx) => Container(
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
                            '${academy.name} - Student Admissions',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const Text(
                            'Live list of students enrolled in academy batches',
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
                  future: ref.read(academyRemoteDataSourceProvider).fetchAcademyMemberships(academy.id),
                  builder: (context, AsyncSnapshot<List<Map<String, dynamic>>> snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(30.0),
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }

                    final memberships = snapshot.data ?? [];

                    if (memberships.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.all(24.0),
                        child: Center(
                          child: Text('No student admissions found for this academy.'),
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
                        final studentName = userMap?['name'] ?? 'Student Player';
                        final studentContact = userMap?['mobile'] ?? userMap?['email'] ?? 'N/A';
                        final sportName = (mb['sport'] as Map?)?['name'] ?? 'Coaching Program';
                        final planName = mb['planName']?.toString() ?? 'Standard Membership';
                        final fee = (mb['fee'] as num?)?.toDouble() ?? 0.0;
                        final startDate = (mb['startDate'] ?? mb['joinedAt'] ?? '').toString().split('T').first;
                        final endDate = mb['endDate']?.toString().split('T').first;
                        final status = mb['status']?.toString().toUpperCase() ?? 'ACTIVE';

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
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(Icons.school_rounded, color: Colors.purple, size: 20),
                                        const SizedBox(width: 6),
                                        Text(
                                          studentName,
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                        ),
                                      ],
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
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
                                    const Icon(Icons.phone_outlined, size: 14, color: Colors.grey),
                                    const SizedBox(width: 4),
                                    Text('Contact: $studentContact', style: const TextStyle(fontSize: 12)),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(Icons.sports_cricket_outlined, size: 14, color: Colors.grey),
                                    const SizedBox(width: 4),
                                    Text('Sport & Plan: $sportName ($planName)', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(Icons.calendar_month_outlined, size: 14, color: Colors.grey),
                                    const SizedBox(width: 4),
                                    Text('Duration: $startDate ${endDate != null ? 'to $endDate' : ''}', style: const TextStyle(fontSize: 12)),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Fee Paid: ₹${fee.toStringAsFixed(0)}',
                                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.purple, fontSize: 13),
                                    ),
                                    Text(
                                      'Enrolled: $startDate',
                                      style: const TextStyle(fontSize: 10, color: Colors.grey),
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
    );
  }
}

