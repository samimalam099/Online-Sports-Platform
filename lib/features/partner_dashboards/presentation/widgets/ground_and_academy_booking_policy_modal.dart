import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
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
  bool _isHindi = false;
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
          const SnackBar(
            content: Text('✅ Policy terms accepted and recorded with backend!'),
            backgroundColor: AppColors.primaryGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isAccepting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to record acceptance: $e')),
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
                      const Text(
                        'Ground & Academy Policy',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        _isHindi
                            ? 'बुकिंग नियम, स्लॉट शर्तें और कैंसलेशन स्लैब्स'
                            : 'Official Booking Rules, Slot Terms & Slabs',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                // Hindi/English Toggle Pill
                InkWell(
                  onTap: () => setState(() => _isHindi = !_isHindi),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: _isHindi
                          ? AppColors.primaryGreen.withAlpha(25)
                          : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: _isHindi
                            ? AppColors.primaryGreen
                            : Colors.grey.shade300,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.translate_rounded,
                          size: 13,
                          color: _isHindi
                              ? AppColors.primaryGreen
                              : Colors.grey.shade700,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _isHindi ? 'हिंदी' : 'EN',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: _isHindi
                                ? AppColors.primaryGreen
                                : Colors.grey.shade800,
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
            tabs: const [
              Tab(
                  icon: Icon(Icons.stadium_rounded, size: 18),
                  text: 'Grounds & Turfs'),
              Tab(
                  icon: Icon(Icons.school_rounded, size: 18),
                  text: 'Academies'),
              Tab(
                  icon: Icon(Icons.tune_rounded, size: 18),
                  text: 'Custom Rules'),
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
                      _buildGroundsTab(),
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

  Widget _buildGroundsTab() {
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
                    Text(
                      _isHindi
                          ? 'मानक ग्राउंड बुकिंग नीति (RBI व उपभोक्ता सुरक्षा)'
                          : 'Standard Ground Booking Policy (RBI Protected)',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _isHindi
                      ? 'प्लेक्सेरा पर सभी टर्फ, बॉक्स क्रिकेट व स्पोर्ट्स ग्राउंड्स निम्नलिखित लाइव नियमों के तहत संचालित होते हैं:'
                      : 'All turfs, box cricket pitches, and outdoor sports venues operate under these synchronized rules:',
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
            title: _isHindi
                ? '1. 10-मिनट अस्थायी स्लॉट होल्ड'
                : '1. 10-Minute Temporary Hold',
            desc: _isHindi
                ? 'जब यूजर स्लॉट चुनता है, तो भुगतान पूरा करने के लिए 10 मिनट का रिज़र्वेशन होल्ड टाइमर शुरू होता है। समय समाप्त होने पर स्लॉट पुनः उपलब्ध हो जाता है।'
                : 'Selected time slots are held securely for 10 minutes to finish UPI/card payment. If incomplete, the slot auto-releases.',
          ),
          _buildRuleTile(
            icon: Icons.qr_code_scanner_rounded,
            color: Colors.purple,
            title: _isHindi
                ? '2. डिजिटल क्यूआर चेक-इन अनिवार्य'
                : '2. Digital QR Code Check-In',
            desc: _isHindi
                ? 'उपयोगकर्ता को ग्राउंड रिसेप्शन पर अपनी डिजिटल बुकिंग पास का क्यूआर कोड दिखाना होगा। खिलाड़ी को स्लॉट से 10 मिनट पहले पहुंचना होगा।'
                : 'Players must arrive at the venue 10 minutes prior and scan their in-app QR Booking Pass at reception.',
          ),
          _buildRuleTile(
            icon: Icons.percent_rounded,
            color: Colors.teal,
            title: _isHindi
                ? '3. पारदर्शी कैंसलेशन स्लैब्स (100% / 50% / 0%)'
                : '3. Transparent Cancellation Tiers',
            desc: _isHindi
                ? '• 24+ घंटे पहले: 100% पूरा रिफंड\n• 12 से 24 घंटे पहले: 50% रिफंड\n• 12 घंटे से कम: 0% रिफंड\n• यदि मालिक कैंसल करे: 100% रिफंड तत्काल।'
                : '• >= 24 hours prior: 100% full refund\n• 12 to 24 hours prior: 50% refund\n• < 12 hours prior: 0% standard refund\n• Owner cancellation: 100% full refund guaranteed.',
          ),
          _buildRuleTile(
            icon: Icons.sports_tennis_rounded,
            color: Colors.orange,
            title: _isHindi
                ? '4. उचित जूते व खेल आचरण'
                : '4. Footwear & Equipment Rules',
            desc: _isHindi
                ? 'सिंथेटिक टर्फ पर मेटल स्पाइक्स पूरी तरह प्रतिबंधित हैं। केवल टर्फ या नॉन-मार्किंग शूज मान्य हैं।'
                : 'Rubber turf shoes or non-marking studs only. Metal spikes are strictly prohibited on synthetic grass.',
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
                      'Platform Hold Policy: ${_bookingPolicy!.summary}',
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
            const Text(
              'Official Policy Text (Live from Backend)',
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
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
                _isHindi && _groundPolicy!.contentHindi != null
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
                        _isHindi
                            ? 'स्पोर्ट्स अकादमी प्रवेश व बैच नियम'
                            : 'Sports Academy Admissions & Batch Rules',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Colors.purple,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _isHindi
                            ? 'छात्रों, अभिभावकों एवं अकादमी संचालकों के लिए सत्यापित नीति:'
                            : 'Verified standards for students, parents, and academy directors:',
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
            title: _isHindi
                ? '1. बैच नामांकन व रद्दीकरण खिड़की'
                : '1. Batch Enrollment & Cancellation Window',
            desc: _isHindi
                ? 'बैच शुरू होने से कम से कम 24 घंटे पहले रद्द करने पर 100% शुल्क वापस योग्य है। बैच प्रारंभ के बाद स्थानांतरण 7 दिनों के भीतर अनुमत है।'
                : 'Full 100% refund eligible if cancelled 24 hours prior to batch start date. Batch transfers permitted within first 7 days.',
          ),
          _buildRuleTile(
            icon: Icons.person_pin_rounded,
            color: Colors.indigo,
            title: _isHindi
                ? '2. कोच प्रमाणन व सुरक्षा मानक'
                : '2. Certified Coaches & Athlete Safety',
            desc: _isHindi
                ? 'सभी अकादमी प्रशिक्षक प्रमाणित होने चाहिए। परिसर में प्राथमिक चिकित्सा किट और आपातकालीन संपर्क उपलब्ध रहना अनिवार्य है।'
                : 'All academy sessions must be conducted by verified coaches. First aid kits and emergency contacts must be on site.',
          ),
          _buildRuleTile(
            icon: Icons.calendar_month_rounded,
            color: Colors.green,
            title: _isHindi
                ? '3. उपस्थिति व सत्र पुनर्निर्धारण'
                : '3. Attendance & Makeup Sessions',
            desc: _isHindi
                ? 'मौसम या अप्रत्याशित कारणों से रद्द सत्रों का बैकअप सत्र 30 दिनों के भीतर आयोजित किया जाना चाहिए।'
                : 'Sessions cancelled due to weather or technical faults must offer replacement makeup classes within 30 days.',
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
                      'Statutory Refund Policy: ${_refundPolicy!.summary}',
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
            _isHindi
                ? 'अपने वेन्यू के लिए कस्टम कैंसलेशन नियम सेट करें'
                : 'Customize Venue-Specific Cancellation Policy',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            _isHindi
                ? 'नीचे दिए गए अपने ग्राउंड या अकादमी को चुनें और उसके नियम अपडेट करें (बैकएंड से तुरंत कनेक्ट होगा):'
                : 'Select your registered ground or academy to view and update its real-time policy:',
            style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 16),

          // Ground Picker & Editor
          groundsAsync.when(
            data: (grounds) {
              if (grounds.isEmpty) {
                return const Text(
                    'No grounds registered under this partner account.',
                    style: TextStyle(fontSize: 12, color: Colors.grey));
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Select Sports Ground:',
                      style:
                          TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<SportsVenue>(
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
            error: (err, _) => Text('Error loading grounds: $err'),
          ),

          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 16),

          // Academy Picker & Editor
          academiesAsync.when(
            data: (academies) {
              if (academies.isEmpty) {
                return const Text(
                  'No academies registered under this partner account.',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Select Sports Academy:',
                      style:
                          TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<dynamic>(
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
                  '${venue.name} Policy Settings',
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
              const Text('Minimum Cancellation Window:',
                  style: TextStyle(fontSize: 12)),
              Text(
                '${_venuePolicy!.minimumCancellationHours} Hours Before Slot',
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
            label: '${_venuePolicy!.minimumCancellationHours} hrs',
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
            title: const Text('Allow Player Cancellations',
                style: TextStyle(fontSize: 12.5)),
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
            title: const Text('Allow Slot Rescheduling',
                style: TextStyle(fontSize: 12.5)),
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
                            const SnackBar(
                              content: Text(
                                  '✅ Venue booking policy saved to backend!'),
                              backgroundColor: AppColors.primaryGreen,
                            ),
                          );
                        }
                      } catch (e) {
                        if (mounted) {
                          setState(() => _isSavingVenuePolicy = false);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Failed to update: $e')),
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
                  ? 'Saving to Backend...'
                  : 'Save Policy to Backend'),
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
                  '$acadName Admission Rules',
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
              const Text('Full Refund Cancellation Window:',
                  style: TextStyle(fontSize: 12)),
              Text(
                '${_academyPolicy!.cancellationWindowHours} Hours Prior',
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
            label: '${_academyPolicy!.cancellationWindowHours} hrs',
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
                            const SnackBar(
                              content: Text(
                                  '✅ Academy admission policy saved to backend!'),
                              backgroundColor: Colors.purple,
                            ),
                          );
                        }
                      } catch (e) {
                        if (mounted) {
                          setState(() => _isSavingAcademyPolicy = false);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Failed to update: $e')),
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
                  ? 'Saving to Backend...'
                  : 'Save Academy Policy to Backend'),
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
                            ? (_isHindi
                                ? 'नीति स्वीकृत (v1.0)'
                                : 'Policy Accepted (v1.0)')
                            : (_isHindi
                                ? 'स्वीकृति लंबित'
                                : 'Acceptance Pending'),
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
                    _isHindi
                        ? 'कानूनी व वित्तीय नियमों का अनुपालन'
                        : 'Compliant with Indian IT & Escrow Rules',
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
                  _isHindi ? 'स्वीकार करें' : 'Accept Terms',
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
                child: const Row(
                  children: [
                    Icon(Icons.check, size: 14, color: AppColors.primaryGreen),
                    SizedBox(width: 4),
                    Text(
                      'Verified Partner',
                      style: TextStyle(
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
