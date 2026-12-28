import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/localization/language_selector_modal.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/utils/navigation_utils.dart';
import '../../../academies/data/models/academy_model.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../../grounds/domain/entities/sports_venue.dart';
import '../../../notifications/presentation/providers/notification_providers.dart';
import '../../../payments/presentation/providers/payment_providers.dart';
import '../providers/business_owner_providers.dart';
import '../widgets/academy_form_dialog.dart';
import '../widgets/partner_academy_card.dart';
import '../widgets/partner_ground_card.dart';
import '../../../notifications/domain/entities/notification_enums.dart';
import '../widgets/partner_notification_bell.dart';
import '../widgets/ground_and_academy_booking_policy_modal.dart';
import '../../../../core/widgets/export_excel_sheet.dart';
import '../../../academies/presentation/widgets/academy_daily_attendance_sheet.dart';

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
        title: Text(ctx.tr('Confirm Logout')),
        content: Text(
          ctx.tr('Are you sure you want to log out of Ground & Academies Hub?'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(ctx.tr('Cancel')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(ctx.tr('Logout'), style: const TextStyle(color: Colors.white)),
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
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primaryGreen.withAlpha(25),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.primaryGreen.withAlpha(70),
                      ),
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

            // Live Partner Notification Bell
            const PartnerNotificationBell(
  allowedCategories: {
    NotificationCategory.booking,
    NotificationCategory.academy,
    NotificationCategory.coach,
  },
),

            // Multi-Language Selector Pill
            Consumer(
              builder: (context, ref, _) {
                final currentLang = ref.watch(currentLanguageProvider);
                return InkWell(
                  onTap: () => showLanguageSelectorModal(context, ref),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    margin:
                        const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(20),
                      borderRadius: BorderRadius.circular(16),
                      border:
                          Border.all(color: AppColors.primary.withAlpha(60)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          currentLang.flag,
                          style: const TextStyle(fontSize: 12),
                        ),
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

            // Overflow Menu
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert_rounded),
              onSelected: (val) {
                switch (val) {
                  case 'export_ground_excel':
                    final gList = groundsAsync.valueOrNull ?? [];
                    ExcelExportSheet.show(
                      context,
                      role: ExportDashboardRole.groundOwner,
                      grounds: gList
                          .map((g) => ExportEntityOption(id: g.id, label: g.name))
                          .toList(),
                    );
                    break;
                  case 'academy_daily_attendance':
                    final attAcademies = academiesAsync.valueOrNull ?? [];
                    AcademyDailyAttendanceSheet.show(
                      context,
                      academies: attAcademies
                          .map((a) => ExportEntityOption(id: a.id, label: a.name))
                          .toList(),
                    );
                    break;
                  case 'export_academy_excel':
                    final aList = academiesAsync.valueOrNull ?? [];
                    ExcelExportSheet.show(
                      context,
                      role: ExportDashboardRole.academyOwner,
                      academies: aList
                          .map((a) => ExportEntityOption(id: a.id, label: a.name))
                          .toList(),
                    );
                    break;
                  case 'booking_policy':
                    GroundAndAcademyBookingPolicyModal.show(context);
                    break;
                  case 'settings':
                    context.push(AppRoutes.settings);
                    break;
                  case 'register_ground':
                    context.push(AppRoutes.groundAdd);
                    break;
                  case 'register_academy':
                    AcademyFormDialog.show(context, ref);
                    break;
                  case 'wallet':
                    context.push(AppRoutes.wallet);
                    break;
                  case 'refresh':
                    _refreshAll();
                    break;
                  case 'logout':
                    _handleLogout();
                    break;
                }
              },
              itemBuilder: (ctx) => [
                PopupMenuItem(
                  value: 'export_ground_excel',
                  child: Row(
                    children: [
                      const Icon(Icons.table_chart_outlined,
                          color: AppColors.primaryGreen, size: 20),
                      const SizedBox(width: 10),
                      Text(ctx.tr('Export Ground Excel'),
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'academy_daily_attendance',
                  child: Row(
                    children: [
                      const Icon(Icons.fact_check_rounded,
                          color: AppColors.primaryGreen, size: 20),
                      const SizedBox(width: 10),
                      Text(ctx.tr('Daily Attendance'),
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'export_academy_excel',
                  child: Row(
                    children: [
                      const Icon(Icons.table_chart_outlined,
                          color: AppColors.primary, size: 20),
                      const SizedBox(width: 10),
                      Text(ctx.tr('Export Academy Excel'),
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'booking_policy',
                  child: Row(
                    children: [
                      const Icon(Icons.policy_rounded,
                          color: AppColors.primary, size: 20),
                      const SizedBox(width: 10),
                      Text(ctx.tr('Booking Policy & Rules'),
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'settings',
                  child: Row(
                    children: [
                      const Icon(Icons.settings_rounded,
                          color: Color(0xFF4B5563), size: 20),
                      const SizedBox(width: 10),
                      Text(ctx.tr('Hub Settings')),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                PopupMenuItem(
                  value: 'register_ground',
                  child: Row(
                    children: [
                      const Icon(Icons.stadium_rounded,
                          color: AppColors.primary, size: 20),
                      const SizedBox(width: 10),
                      Text(ctx.tr('Register Sports Ground')),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'register_academy',
                  child: Row(
                    children: [
                      const Icon(Icons.school_rounded,
                          color: Colors.purple, size: 20),
                      const SizedBox(width: 10),
                      Text(ctx.tr('Register Sports Academy')),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'wallet',
                  child: Row(
                    children: [
                      const Icon(Icons.account_balance_wallet_rounded,
                          color: AppColors.primaryGreen, size: 20),
                      const SizedBox(width: 10),
                      Text(ctx.tr('wallet')),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                PopupMenuItem(
                  value: 'refresh',
                  child: Row(
                    children: [
                      const Icon(Icons.refresh_rounded, size: 20),
                      const SizedBox(width: 10),
                      Text(ctx.tr('Refresh Hub')),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'logout',
                  child: Row(
                    children: [
                      const Icon(Icons.logout_rounded, color: Colors.red, size: 20),
                      const SizedBox(width: 10),
                      Text(ctx.tr('Logout Hub'), style: const TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
            ),
          ],
          bottom: TabBar(
            controller: _tabController,
            tabs: [
              Tab(
                icon: const Icon(Icons.stadium_rounded),
                text: context.tr('Grounds / Turfs'),
              ),
              Tab(
                icon: const Icon(Icons.school_rounded),
                text: context.tr('academies'),
              ),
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
                          Text(
                            context.tr('My Sports Grounds ({count})', {'count': '${grounds.length}'}),
                            style: AppTypography.h3,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            context.tr('Manage your turfs, courts, boundaries & hourly slots'),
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
                      label: Text(context.tr('Add Ground')),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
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
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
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
                                  child: const Icon(
                                    Icons.school_rounded,
                                    color: Colors.purple,
                                    size: 18,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        context.tr('Academy & Student Admissions ({count})', {'count': '${academies.length}'}),
                                        style: TextStyle(
                                          color: Colors.purple.shade900,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                        ),
                                      ),
                                      Text(
                                        context.tr('Tap to view registered academy batches & admitted students'),
                                        style: TextStyle(
                                          color: Colors.purple.shade700,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.purple,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        context.tr('View'),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(
                                        Icons.arrow_forward_rounded,
                                        color: Colors.white,
                                        size: 12,
                                      ),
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
                            child: const Icon(
                              Icons.stadium_rounded,
                              size: 48,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            context.tr('No Sports Grounds Registered Yet'),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            context.tr('Register your turf, court, or stadium to enable online bookings and slot management.'),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton.icon(
                            onPressed: () => context.push(AppRoutes.groundAdd),
                            icon: const Icon(Icons.add_business_rounded),
                            label: Text(context.tr('Register Your First Ground')),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 12,
                              ),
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
                      return PartnerGroundCard(venue: venue);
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
          child: Text(context.tr('Error loading grounds: {error}', {'error': '$err'})),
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
                          Text(
                            context.tr('My Sports Academies ({count})', {'count': '${academies.length}'}),
                            style: AppTypography.h3,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            context.tr('Manage students, batches, programs & practice nets'),
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => AcademyFormDialog.show(context, ref),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: Text(context.tr('Add Academy')),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                ),
                AppSpacing.gapMd,
                // Quick jump to grounds banner (if user has grounds)
                ref.watch(myGroundsNotifierProvider).maybeWhen(
                      data: (grounds) {
                        if (grounds.isEmpty) return const SizedBox.shrink();
                        return InkWell(
                          onTap: () => _tabController.animateTo(0),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.blue.shade200),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.shade100,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.stadium_rounded,
                                    color: AppColors.primary,
                                    size: 18,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        context.tr('Turfs & Ground Slots ({count})', {'count': '${grounds.length}'}),
                                        style: TextStyle(
                                          color: Colors.blue.shade900,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                        ),
                                      ),
                                      Text(
                                        context.tr('Tap to view turf bookings & configure slot pricing'),
                                        style: TextStyle(
                                          color: Colors.blue.shade700,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        context.tr('View'),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(
                                        Icons.arrow_forward_rounded,
                                        color: Colors.white,
                                        size: 12,
                                      ),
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
                            child: const Icon(
                              Icons.school_rounded,
                              size: 48,
                              color: Colors.purple,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            context.tr('No Sports Academies Registered Yet'),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            context.tr('Register your coaching academy to enroll students, organize batches and manage practice nets.'),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton.icon(
                            onPressed: () =>
                                AcademyFormDialog.show(context, ref),
                            icon: const Icon(Icons.add_business_rounded),
                            label: Text(context.tr('Register Your First Academy')),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.purple,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 12,
                              ),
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
                      return PartnerAcademyCard(academy: academy);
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
          child: Text(context.tr('Error loading academies: {error}', {'error': '$err'})),
        ),
      ),
    );
  }
}
