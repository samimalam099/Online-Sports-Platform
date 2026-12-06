import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/localization/language_selector_modal.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../academies/domain/entities/cancellation_policy.dart';
import '../../../academies/presentation/providers/academy_providers.dart';
import '../../../grounds/domain/entities/sports_venue.dart';
import '../../../grounds/domain/entities/venue_cancellation_policy.dart';
import '../../../grounds/presentation/providers/ground_providers.dart';
import '../../../policies/domain/entities/policy_item.dart';
import '../../../policies/presentation/providers/policies_providers.dart';
import '../providers/business_owner_providers.dart';

class GroundAndAcademyBookingPolicyModal extends ConsumerStatefulWidget {
  const GroundAndAcademyBookingPolicyModal({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const GroundAndAcademyBookingPolicyModal(),
    );
  }

  @override
  ConsumerState<GroundAndAcademyBookingPolicyModal> createState() =>
      _GroundAndAcademyBookingPolicyModalState();
}

class _GroundAndAcademyBookingPolicyModalState
    extends ConsumerState<GroundAndAcademyBookingPolicyModal>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = true;
  bool _isAccepting = false;

  PolicyItem? _groundPolicy;
  PolicyItem? _bookingPolicy;
  PolicyItem? _refundPolicy;
  List<Map<String, dynamic>> _myAcceptances = [];

  // Selected ground for custom policy editing
  SportsVenue? _selectedGround;
  VenueCancellationPolicy? _venuePolicy;
  bool _isLoadingVenuePolicy = false;
  bool _isSavingVenuePolicy = false;

  // Selected academy for custom policy editing
  dynamic _selectedAcademy;
  CancellationPolicy? _academyPolicy;
  bool _isLoadingAcademyPolicy = false;
  bool _isSavingAcademyPolicy = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadBackendData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadBackendData() async {
    setState(() => _isLoading = true);
    final ds = ref.read(policiesRemoteDataSourceProvider);

    try {
      final results = await Future.wait([
        ds.fetchPolicyByType('GROUND_ACADEMY_POLICY'),
        ds.fetchPolicyByType('BOOKING_POLICY'),
        ds.fetchPolicyByType('REFUND_CANCELLATION'),
        ds.fetchMyAcceptances(),
      ]);

      if (mounted) {
        setState(() {
          _groundPolicy = results[0] as PolicyItem;
          _bookingPolicy = results[1] as PolicyItem;
          _refundPolicy = results[2] as PolicyItem;
          _myAcceptances = results[3] as List<Map<String, dynamic>>;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  bool get _hasAcceptedLatest {
    if (_groundPolicy == null || _groundPolicy!.versionId.isEmpty) return false;
    final vId = _groundPolicy!.versionId;
    return _myAcceptances.any((a) => a['policyVersionId'] == vId);
  }

  Future<void> _acceptPolicy() async {
    if (_groundPolicy == null || _groundPolicy!.versionId.isEmpty) return;
    setState(() => _isAccepting = true);

    try {
      final ds = ref.read(policiesRemoteDataSourceProvider);
      await ds.recordAcceptance(_groundPolicy!.versionId);
      final updatedAcceptances = await ds.fetchMyAcceptances();
      if (mounted) {
        setState(() {
          _myAcceptances = updatedAcceptances;
          _isAccepting = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('✅ Policy terms accepted and recorded with backend!')),
            backgroundColor: AppColors.primaryGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isAccepting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('Failed to record acceptance: {error}', {'error': '$e'}))),
        );
      }
    }
  }

  Future<void> _loadGroundPolicy(SportsVenue ground) async {
    setState(() {
      _selectedGround = ground;
      _isLoadingVenuePolicy = true;
    });

    try {
      final policy = await ref
          .read(groundRemoteDataSourceProvider)
          .getCancellationPolicy(ground.id);
      if (mounted) {
        setState(() {
          _venuePolicy = policy;
          _isLoadingVenuePolicy = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoadingVenuePolicy = false);
      }
    }
  }

  Future<void> _loadAcademyPolicy(dynamic academy) async {
    setState(() {
      _selectedAcademy = academy;
      _isLoadingAcademyPolicy = true;
    });

    try {
      final acadId = academy is Map
          ? (academy['id'] ?? '')
          : (academy.id ?? '').toString();
      final policy = await ref
          .read(academyRemoteDataSourceProvider)
          .getCancellationPolicy(acadId.toString());
      if (mounted) {
        setState(() {
          _academyPolicy = policy;
          _isLoadingAcademyPolicy = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoadingAcademyPolicy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final groundsAsync = ref.watch(myGroundsNotifierProvider);
    final academiesAsync = ref.watch(myAcademiesNotifierProvider);
    final currentLang = ref.watch(currentLanguageProvider);
    final isHindi = currentLang.code == 'hi';

    return Container(
      height: MediaQuery.of(context).size.height * 0.90,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Drag Handle
          const SizedBox(height: 12),
          Container(
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 14),

          // Modal Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(20),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.policy_rounded,
                    color: AppColors.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr('Ground & Academy Policy'),
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        context.tr('Official Booking Rules, Slot Terms & Slabs'),
                        style: TextStyle(
                          fontSize: 11.5,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                // Multi-Language Selector Pill
                InkWell(
                  onTap: () => showLanguageSelectorModal(context, ref),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(20),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.primary.withAlpha(60),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(currentLang.flag, style: const TextStyle(fontSize: 12)),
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
                ),
                const SizedBox(width: 6),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(context),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Tabs
          TabBar(
            controller: _tabController,
            labelColor: AppColors.primary,
            unselectedLabelColor: Colors.grey.shade600,
            indicatorColor: AppColors.primary,
            indicatorWeight: 3,
            labelStyle:
                const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            tabs: [
              Tab(
                  icon: const Icon(Icons.stadium_rounded, size: 18),
                  text: context.tr('Grounds & Turfs')),
              Tab(
                  icon: const Icon(Icons.school_rounded, size: 18),
                  text: context.tr('academies')),
              Tab(
                  icon: const Icon(Icons.tune_rounded, size: 18),
                  text: context.tr('Custom Rules')),
            ],
          ),
          const Divider(height: 1),

          // Tab Content
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : TabBarView(
                    controller: _tabController,
                    children: [
                      _buildGroundsTab(isHindi),
                      _buildAcademiesTab(),
                      _buildCustomRulesTab(groundsAsync, academiesAsync),
                    ],
                  ),
          ),

          // Legal Compliance & Acceptance Footer
          _buildFooter(),
        ],
      ),
    );
  }

  Widget _buildGroundsTab(bool isHindi) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Highlights Banner
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primary.withAlpha(15),
                  AppColors.primaryGreen.withAlpha(15),
                ],
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.primary.withAlpha(30)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.verified_user_rounded,
                        color: AppColors.primaryGreen, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        context.tr('Standard Ground Booking Policy (RBI Protected)'),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  context.tr('All turfs, box cricket pitches, and outdoor sports venues operate under these synchronized rules:'),
                  style: TextStyle(fontSize: 11.5, color: Colors.grey.shade700),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Core Rules Cards
          _buildRuleTile(
            icon: Icons.timer_outlined,
            color: Colors.blue,
            title: context.tr('1. 10-Minute Temporary Hold'),
            desc: context.tr('Selected time slots are held securely for 10 minutes to finish UPI/card payment. If incomplete, the slot auto-releases.'),
          ),
          _buildRuleTile(
            icon: Icons.qr_code_scanner_rounded,
            color: Colors.purple,
            title: context.tr('2. Digital QR Code Check-In'),
            desc: context.tr('Players must arrive at the venue 10 minutes prior and scan their in-app QR Booking Pass at reception.'),
          ),
          _buildRuleTile(
            icon: Icons.percent_rounded,
            color: Colors.teal,
            title: context.tr('3. Transparent Cancellation Tiers'),
            desc: context.tr('• >= 24 hours prior: 100% full refund\n• 12 to 24 hours prior: 50% refund\n• < 12 hours prior: 0% standard refund\n• Owner cancellation: 100% full refund guaranteed.'),
          ),
          _buildRuleTile(
            icon: Icons.sports_tennis_rounded,
            color: Colors.orange,
            title: context.tr('4. Footwear & Equipment Rules'),
            desc: context.tr('Rubber turf shoes or non-marking studs only. Metal spikes are strictly prohibited on synthetic grass.'),
          ),

          if (_bookingPolicy != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withAlpha(10),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.blue.withAlpha(30)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline, size: 16, color: Colors.blue),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${context.tr('Platform Hold Policy')}: ${context.tr('policy_summary_booking')}',
                      style:
                          const TextStyle(fontSize: 11, color: Colors.black87),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 16),
          // Backend Raw Markdown Section
          if (_groundPolicy?.content != null) ...[
            Text(
              context.tr('Official Policy Text (Live from Backend)'),
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Text(
                isHindi && _groundPolicy!.contentHindi != null
                    ? _groundPolicy!.contentHindi!
                    : _groundPolicy!.content,
                style: const TextStyle(
                    fontSize: 11, height: 1.45, color: Colors.black87),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAcademiesTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.purple.withAlpha(15),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.purple.withAlpha(30)),
            ),
            child: Row(
              children: [
                const Icon(Icons.school_outlined,
                    color: Colors.purple, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr('Sports Academy Admissions & Batch Rules'),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Colors.purple,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        context.tr('Verified standards for students, parents, and academy directors:'),
                        style: TextStyle(
                            fontSize: 11, color: Colors.grey.shade700),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _buildRuleTile(
            icon: Icons.how_to_reg_rounded,
            color: Colors.purple,
            title: context.tr('1. Batch Enrollment & Cancellation Window'),
            desc: context.tr('Full 100% refund eligible if cancelled 24 hours prior to batch start date. Batch transfers permitted within first 7 days.'),
          ),
          _buildRuleTile(
            icon: Icons.person_pin_rounded,
            color: Colors.indigo,
            title: context.tr('2. Certified Coaches & Athlete Safety'),
            desc: context.tr('All academy sessions must be conducted by verified coaches. First aid kits and emergency contacts must be on site.'),
          ),
          _buildRuleTile(
            icon: Icons.calendar_month_rounded,
            color: Colors.green,
            title: context.tr('3. Attendance & Makeup Sessions'),
            desc: context.tr('Sessions cancelled due to weather or technical faults must offer replacement makeup classes within 30 days.'),
          ),
          if (_refundPolicy != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.teal.withAlpha(10),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.teal.withAlpha(30)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.account_balance_outlined,
                      size: 16, color: Colors.teal),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${context.tr('Statutory Refund Policy')}: ${context.tr('policy_summary_refund')}',
                      style:
                          const TextStyle(fontSize: 11, color: Colors.black87),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCustomRulesTab(
    AsyncValue<List<SportsVenue>> groundsAsync,
    AsyncValue<List<dynamic>> academiesAsync,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr('Customize Venue-Specific Cancellation Policy'),
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            context.tr('Select your registered ground or academy to view and update its real-time policy:'),
            style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 16),

          // Ground Picker & Editor
          groundsAsync.when(
            data: (grounds) {
              if (grounds.isEmpty) {
                return Text(
                    context.tr('No grounds registered under this partner account.'),
                    style: const TextStyle(fontSize: 12, color: Colors.grey));
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${context.tr('Select Sports Ground')}:',
                      style:
                          const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<SportsVenue>(
                    isExpanded: true,
                    value: _selectedGround ?? grounds.first,
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    items: grounds.map((g) {
                      return DropdownMenuItem(
                        value: g,
                        child: Text(g.name,
                            style: const TextStyle(fontSize: 13),
                            overflow: TextOverflow.ellipsis),
                      );
                    }).toList(),
                    onChanged: (venue) {
                      if (venue != null) _loadGroundPolicy(venue);
                    },
                  ),
                  if (_isLoadingVenuePolicy)
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (_venuePolicy != null) ...[
                    const SizedBox(height: 14),
                    _buildGroundPolicyEditor(_selectedGround ?? grounds.first),
                  ],
                ],
              );
            },
            loading: () => const LinearProgressIndicator(),
            error: (err, _) => Text(context.tr('Error loading grounds: {error}', {'error': '$err'})),
          ),

          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 16),

          // Academy Picker & Editor
          academiesAsync.when(
            data: (academies) {
              if (academies.isEmpty) {
                return Text(
                  context.tr('No academies registered under this partner account.'),
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${context.tr('Select Sports Academy')}:',
                      style:
                          const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<dynamic>(
                    isExpanded: true,
                    value: _selectedAcademy ?? academies.first,
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    items: academies.map((acad) {
                      final name = acad is Map
                          ? (acad['name'] ?? acad['academyName'] ?? 'Academy')
                          : (acad.name ?? acad.academyName ?? 'Academy');
                      return DropdownMenuItem(
                        value: acad,
                        child: Text(name.toString(),
                            style: const TextStyle(fontSize: 13),
                            overflow: TextOverflow.ellipsis),
                      );
                    }).toList(),
                    onChanged: (acad) {
                      if (acad != null) _loadAcademyPolicy(acad);
                    },
                  ),
                  if (_isLoadingAcademyPolicy)
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (_academyPolicy != null) ...[
                    const SizedBox(height: 14),
                    _buildAcademyPolicyEditor(
                        _selectedAcademy ?? academies.first),
                  ],
                ],
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildGroundPolicyEditor(SportsVenue venue) {
    if (_venuePolicy == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.tune_rounded,
                  size: 18, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.tr('{name} Policy Settings', {'name': venue.name}),
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Notice Hours
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${context.tr('Minimum Cancellation Window')}:',
                  style: const TextStyle(fontSize: 12)),
              Text(
                context.tr('{hours} Hours Before Slot', {'hours': '${_venuePolicy!.minimumCancellationHours}'}),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Slider(
            value: _venuePolicy!.minimumCancellationHours
                .toDouble()
                .clamp(1.0, 48.0),
            min: 1,
            max: 48,
            divisions: 47,
            label: context.tr('{minimumCancellationHours} hrs', {'minimumCancellationHours': '${_venuePolicy!.minimumCancellationHours}'}),
            onChanged: (val) {
              setState(() {
                _venuePolicy = VenueCancellationPolicy(
                  id: _venuePolicy!.id,
                  venueId: _venuePolicy!.venueId,
                  minimumCancellationHours: val.round(),
                  refundPercentage: _venuePolicy!.refundPercentage,
                  allowCancellation: _venuePolicy!.allowCancellation,
                  allowReschedule: _venuePolicy!.allowReschedule,
                  description: _venuePolicy!.description,
                );
              });
            },
          ),

          // Allow Cancellation Toggle
          SwitchListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(context.tr('Allow Player Cancellations'),
                style: const TextStyle(fontSize: 12.5)),
            value: _venuePolicy!.allowCancellation,
            onChanged: (val) {
              setState(() {
                _venuePolicy = VenueCancellationPolicy(
                  id: _venuePolicy!.id,
                  venueId: _venuePolicy!.venueId,
                  minimumCancellationHours:
                      _venuePolicy!.minimumCancellationHours,
                  refundPercentage: _venuePolicy!.refundPercentage,
                  allowCancellation: val,
                  allowReschedule: _venuePolicy!.allowReschedule,
                  description: _venuePolicy!.description,
                );
              });
            },
          ),

          // Allow Reschedule Toggle
          SwitchListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(context.tr('Allow Slot Rescheduling'),
                style: const TextStyle(fontSize: 12.5)),
            value: _venuePolicy!.allowReschedule,
            onChanged: (val) {
              setState(() {
                _venuePolicy = VenueCancellationPolicy(
                  id: _venuePolicy!.id,
                  venueId: _venuePolicy!.venueId,
                  minimumCancellationHours:
                      _venuePolicy!.minimumCancellationHours,
                  refundPercentage: _venuePolicy!.refundPercentage,
                  allowCancellation: _venuePolicy!.allowCancellation,
                  allowReschedule: val,
                  description: _venuePolicy!.description,
                );
              });
            },
          ),
          const SizedBox(height: 10),

          // Save button connected to backend
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isSavingVenuePolicy
                  ? null
                  : () async {
                      setState(() => _isSavingVenuePolicy = true);
                      try {
                        await ref
                            .read(groundRemoteDataSourceProvider)
                            .updateCancellationPolicy(venue.id, {
                          'minimumCancellationHours':
                              _venuePolicy!.minimumCancellationHours,
                          'refundPercentage': _venuePolicy!.refundPercentage,
                          'allowCancellation': _venuePolicy!.allowCancellation,
                          'allowReschedule': _venuePolicy!.allowReschedule,
                          'description':
                              'Cancellations allowed up to ${_venuePolicy!.minimumCancellationHours} hours before slot.',
                        });
                        if (mounted) {
                          setState(() => _isSavingVenuePolicy = false);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(context.tr(
                                  '✅ Venue booking policy saved to backend!')),
                              backgroundColor: AppColors.primaryGreen,
                            ),
                          );
                        }
                      } catch (e) {
                        if (mounted) {
                          setState(() => _isSavingVenuePolicy = false);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(context.tr('Failed to update: {error}', {'error': '$e'}))),
                          );
                        }
                      }
                    },
              icon: _isSavingVenuePolicy
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.cloud_upload_rounded, size: 16),
              label: Text(_isSavingVenuePolicy
                  ? context.tr('Saving to Backend...')
                  : context.tr('Save Policy to Backend')),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAcademyPolicyEditor(dynamic academy) {
    if (_academyPolicy == null) return const SizedBox.shrink();
    final acadId =
        academy is Map ? (academy['id'] ?? '') : (academy.id ?? '').toString();
    final acadName = academy is Map
        ? (academy['name'] ?? academy['academyName'] ?? 'Academy')
        : (academy.name ?? academy.academyName ?? 'Academy');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.purple.withAlpha(8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.purple.withAlpha(30)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.school_outlined, size: 18, color: Colors.purple),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.tr('{name} Admission Rules', {'name': '$acadName'}),
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${context.tr('Full Refund Cancellation Window')}:',
                  style: const TextStyle(fontSize: 12)),
              Text(
                context.tr('{hours} Hours Prior', {'hours': '${_academyPolicy!.cancellationWindowHours}'}),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.purple,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Slider(
            value: _academyPolicy!.cancellationWindowHours
                .toDouble()
                .clamp(6.0, 72.0),
            min: 6,
            max: 72,
            divisions: 22,
            activeColor: Colors.purple,
            label: context.tr('{cancellationWindowHours} hrs', {'cancellationWindowHours': '${_academyPolicy!.cancellationWindowHours}'}),
            onChanged: (val) {
              setState(() {
                _academyPolicy = CancellationPolicy(
                  id: _academyPolicy!.id,
                  academyId: _academyPolicy!.academyId,
                  cancellationWindowHours: val.round(),
                  refundPercentage: _academyPolicy!.refundPercentage,
                  rulesDescription: _academyPolicy!.rulesDescription,
                );
              });
            },
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isSavingAcademyPolicy
                  ? null
                  : () async {
                      setState(() => _isSavingAcademyPolicy = true);
                      try {
                        await ref
                            .read(academyRemoteDataSourceProvider)
                            .updateCancellationPolicy(
                          acadId.toString(),
                          {
                            'cancellationWindowHours':
                                _academyPolicy!.cancellationWindowHours,
                            'refundPercentage':
                                _academyPolicy!.refundPercentage,
                            'rulesDescription':
                                'Full refund if cancelled at least ${_academyPolicy!.cancellationWindowHours} hours before batch start date.',
                          },
                        );
                        if (mounted) {
                          setState(() => _isSavingAcademyPolicy = false);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(context.tr(
                                  '✅ Academy admission policy saved to backend!')),
                              backgroundColor: Colors.purple,
                            ),
                          );
                        }
                      } catch (e) {
                        if (mounted) {
                          setState(() => _isSavingAcademyPolicy = false);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(context.tr('Failed to update: {error}', {'error': '$e'}))),
                          );
                        }
                      }
                    },
              icon: _isSavingAcademyPolicy
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.cloud_upload_rounded, size: 16),
              label: Text(_isSavingAcademyPolicy
                  ? context.tr('Saving to Backend...')
                  : context.tr('Save Academy Policy to Backend')),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRuleTile({
    required IconData icon,
    required Color color,
    required String title,
    required String desc,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(5),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withAlpha(20),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  desc,
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.4,
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Icon(
                        _hasAcceptedLatest
                            ? Icons.verified_rounded
                            : Icons.info_outline_rounded,
                        color: _hasAcceptedLatest
                            ? AppColors.primaryGreen
                            : Colors.orange.shade800,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _hasAcceptedLatest
                            ? context.tr('Policy Accepted (v1.0)')
                            : context.tr('Acceptance Pending'),
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: _hasAcceptedLatest
                              ? AppColors.primaryGreen
                              : Colors.orange.shade800,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    context.tr('Compliant with Indian IT & Escrow Rules'),
                    style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            if (!_hasAcceptedLatest)
              ElevatedButton.icon(
                onPressed: _isAccepting ? null : _acceptPolicy,
                icon: _isAccepting
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.check_circle_rounded, size: 16),
                label: Text(
                  context.tr('Accept Terms'),
                  style: const TextStyle(fontSize: 12),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              )
            else
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen.withAlpha(20),
                  borderRadius: BorderRadius.circular(8),
                  border:
                      Border.all(color: AppColors.primaryGreen.withAlpha(60)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check, size: 14, color: AppColors.primaryGreen),
                    const SizedBox(width: 4),
                    Text(
                      context.tr('Verified Partner'),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryGreen,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
