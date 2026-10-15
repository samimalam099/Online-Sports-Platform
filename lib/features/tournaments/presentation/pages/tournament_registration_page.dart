import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../domain/entities/tournament.dart';
import '../providers/tournament_providers.dart';
import '../../../organizer/presentation/providers/organizer_dashboard_provider.dart';
import '../../../organizer/presentation/pages/organizer_team_registrations_page.dart';
import '../../../payments/presentation/providers/payment_providers.dart';
import '../../../payments/presentation/widgets/top_up_and_pay_sheet.dart';
import '../../../payments/presentation/widgets/wallet_pin_dialog.dart';

class SportRoleInfo {
  final String role;
  final String icon;
  final String description;

  const SportRoleInfo({
    required this.role,
    required this.icon,
    required this.description,
  });
}

String getSportIcon(String sportId, String sportName) {
  final s = '${sportId.toLowerCase()} ${sportName.toLowerCase()}';
  if (s.contains('football') || s.contains('soccer')) return '⚽️';
  if (s.contains('cricket')) return '🏏';
  if (s.contains('basketball')) return '🏀';
  if (s.contains('volleyball')) return '🏐';
  if (s.contains('kabaddi')) return '🤼';
  if (s.contains('badminton')) return '🏸';
  if (s.contains('tennis')) return '🎾';
  if (s.contains('hockey')) return '🏑';
  return '🏆';
}

List<SportRoleInfo> getSportRoles(String sportId, String sportName) {
  final s = '${sportId.toLowerCase()} ${sportName.toLowerCase()}';

  if (s.contains('cricket')) {
    return const [
      SportRoleInfo(
          role: 'Batsman', icon: '🏏', description: 'Top / Middle Order Batter'),
      SportRoleInfo(
          role: 'Fast Bowler', icon: '⚡', description: 'Pace & Seam Bowler'),
      SportRoleInfo(
          role: 'Spin Bowler', icon: '🌀', description: 'Slow & Spin Bowler'),
      SportRoleInfo(
          role: 'All-Rounder', icon: '⭐️', description: 'Batting & Bowling Skill'),
      SportRoleInfo(
          role: 'Wicket Keeper', icon: '🧤', description: 'Keeper Behind Stumps'),
      SportRoleInfo(
          role: 'Captain', icon: '👑', description: 'Team Leader & Tactician'),
    ];
  }

  if (s.contains('football') || s.contains('soccer')) {
    return const [
      SportRoleInfo(
          role: 'Goalkeeper', icon: '🧤', description: 'Goal Keeper & Shot Stopper'),
      SportRoleInfo(
          role: 'Defender', icon: '🛡️', description: 'Center / Full Back Defense'),
      SportRoleInfo(
          role: 'Midfielder', icon: '⚽️', description: 'Central & Winger Midfield'),
      SportRoleInfo(
          role: 'Forward / Striker', icon: '🎯', description: 'Primary Goal Scorer'),
      SportRoleInfo(
          role: 'Captain', icon: '👑', description: 'Team Leader & Captain'),
    ];
  }

  if (s.contains('kabaddi')) {
    return const [
      SportRoleInfo(
          role: 'Raider', icon: '🏃', description: 'Attacking Raid Specialist'),
      SportRoleInfo(
          role: 'Corner Defender', icon: '🛡️', description: 'Left / Right Corner Defense'),
      SportRoleInfo(
          role: 'Cover Defender', icon: '🧱', description: 'Left / Right Cover Defense'),
      SportRoleInfo(
          role: 'All-Rounder', icon: '⭐️', description: 'Raiding & Defending Skill'),
      SportRoleInfo(
          role: 'Captain', icon: '👑', description: 'Team Leader & Captain'),
    ];
  }

  if (s.contains('basketball')) {
    return const [
      SportRoleInfo(
          role: 'Point Guard (PG)', icon: '🏀', description: 'Playmaker & Ball Handler'),
      SportRoleInfo(
          role: 'Shooting Guard (SG)', icon: '🎯', description: 'Perimeter Scorer'),
      SportRoleInfo(
          role: 'Small Forward (SF)', icon: '⚡', description: 'Versatile Wing Scorer'),
      SportRoleInfo(
          role: 'Power Forward (PF)', icon: '🏋️', description: 'Inside Scorer & Rebounder'),
      SportRoleInfo(
          role: 'Center (C)', icon: '🛡️', description: 'Rim Protector & Post Player'),
    ];
  }

  if (s.contains('volleyball')) {
    return const [
      SportRoleInfo(
          role: 'Setter', icon: '🏐', description: 'Play Constructor & Setter'),
      SportRoleInfo(
          role: 'Outside Hitter', icon: '💥', description: 'Primary Wing Attacker'),
      SportRoleInfo(
          role: 'Middle Blocker', icon: '🧱', description: 'Net Blocker & Quick Hitter'),
      SportRoleInfo(
          role: 'Libero', icon: '🛡️', description: 'Defensive Specialist'),
    ];
  }

  if (s.contains('badminton') || s.contains('tennis')) {
    return const [
      SportRoleInfo(
          role: 'Singles Player', icon: '🏸', description: 'Singles Match Player'),
      SportRoleInfo(
          role: 'Doubles Specialist', icon: '👥', description: 'Doubles Pair Player'),
    ];
  }

  if (s.contains('hockey')) {
    return const [
      SportRoleInfo(
          role: 'Goalkeeper', icon: '🧤', description: 'Goal Keeper'),
      SportRoleInfo(
          role: 'Full Back', icon: '🛡️', description: 'Defensive Line'),
      SportRoleInfo(role: 'Forward (FW)', icon: '⚽', description: 'Attacker / Striker'),
      SportRoleInfo(role: 'Midfielder (MF)', icon: '🏃', description: 'Playmaker'),
      SportRoleInfo(role: 'Defender (DF)', icon: '🛡️', description: 'Center/Full Back'),
      SportRoleInfo(role: 'Goalkeeper (GK)', icon: '🧤', description: 'Goalie'),
    ];
  } else if (s.contains('basketball')) {
    return const [
      SportRoleInfo(role: 'Point Guard (PG)', icon: '🏀', description: 'Primary ball-handler'),
      SportRoleInfo(role: 'Shooting Guard (SG)', icon: '🎯', description: 'Perimeter scorer'),
      SportRoleInfo(role: 'Small Forward (SF)', icon: '⚡', description: 'Versatile wing'),
      SportRoleInfo(role: 'Power Forward (PF)', icon: '💪', description: 'Interior scorer/rebounder'),
      SportRoleInfo(role: 'Center (C)', icon: '🧱', description: 'Rim protector'),
    ];
  } else if (s.contains('volleyball')) {
    return const [
      SportRoleInfo(role: 'Outside Hitter', icon: '🏐', description: 'Primary attacker'),
      SportRoleInfo(role: 'Setter', icon: '🤲', description: 'Play coordinator'),
      SportRoleInfo(role: 'Middle Blocker', icon: '🧱', description: 'Net blocker'),
      SportRoleInfo(role: 'Opposite Hitter', icon: '💥', description: 'Right side attacker'),
      SportRoleInfo(role: 'Libero', icon: '🛡️', description: 'Defensive specialist'),
    ];
  }
  // Default to Cricket roles
  return const [
    SportRoleInfo(role: 'Batsman', icon: '🏏', description: 'Top/Middle Order Batter'),
    SportRoleInfo(role: 'Bowler', icon: '⚾', description: 'Pace/Spin Bowler'),
    SportRoleInfo(role: 'All-Rounder', icon: '⚡', description: 'Bat & Bowl'),
    SportRoleInfo(role: 'Wicket Keeper', icon: '🧤', description: 'Keeper & Batter'),
  ];
}

List<Map<String, dynamic>> _extractPlayerList(dynamic res) {
  if (res == null) return [];
  if (res is List) {
    return res.whereType<Map>().map((m) => Map<String, dynamic>.from(m)).toList();
  }
  if (res is Map) {
    if (res['data'] is List) {
      return (res['data'] as List)
          .whereType<Map>()
          .map((m) => Map<String, dynamic>.from(m))
          .toList();
    }
    if (res['data'] is Map && (res['data'] as Map)['data'] is List) {
      return ((res['data'] as Map)['data'] as List)
          .whereType<Map>()
          .map((m) => Map<String, dynamic>.from(m))
          .toList();
    }
  }
  return [];
}

final _sharedApiClient = ApiClient(DioClient(SecureStorageService()));

final playerSearchProvider =
    FutureProvider.family<List<Map<String, dynamic>>, String>((ref, query) async {
  final trimmed = query.trim();
  if (trimmed.isEmpty) return [];
  try {
    final res = await _sharedApiClient.get('/players/search', queryParameters: {'q': trimmed});
    return _extractPlayerList(res);
  } catch (_) {
    return [];
  }
});

const List<String> kIndianCities = [
  'Jaipur', 'Delhi', 'Mumbai', 'Bengaluru', 'Hyderabad', 'Chennai', 'Kolkata',
  'Ahmedabad', 'Pune', 'Surat', 'Lucknow', 'Kanpur', 'Indore', 'Bhopal',
  'Chandigarh', 'Noida', 'Gurgaon', 'Ghaziabad', 'Faridabad', 'Kota',
  'Jodhpur', 'Udaipur', 'Ajmer', 'Bikaner', 'Bhilwara', 'Alwar', 'Sikar',
  'Patna', 'Ranchi', 'Dhanbad', 'Jamshedpur', 'Guwahati', 'Varanasi',
  'Agra', 'Meerut', 'Allahabad', 'Ludhiana', 'Amritsar', 'Dehradun',
  'Nagpur', 'Nashik', 'Thane', 'Vadodara', 'Rajkot', 'Visakhapatnam',
  'Vijayawada', 'Coimbatore', 'Madurai', 'Kochi', 'Trivandrum', 'Raipur'
];

class TournamentRegistrationPage extends ConsumerStatefulWidget {
  final String tournamentId;

  const TournamentRegistrationPage({super.key, required this.tournamentId});

  @override
  ConsumerState<TournamentRegistrationPage> createState() =>
      _TournamentRegistrationPageState();
}

class _TournamentRegistrationPageState
    extends ConsumerState<TournamentRegistrationPage> {
  final _formKey = GlobalKey<FormState>();
  final _teamNameController = TextEditingController();
  final _homeLocationController = TextEditingController(text: 'Jaipur');
  final _captainNameController = TextEditingController();
  final _cityFocusNode = FocusNode();
  bool _hasPrefilledCaptainName = false;
  bool _hasPrefilledHomeCity = false;

  final List<Map<String, dynamic>> _rosterPlayers = [];
  bool _isSubmitting = false;
  bool _agreedToRules = true;

  @override
  void dispose() {
    _teamNameController.dispose();
    _homeLocationController.dispose();
    _captainNameController.dispose();
    _cityFocusNode.dispose();
    super.dispose();
  }

  void _showSearchAndAddPlayerModal() {
    final searchQueryController = TextEditingController();
    String currentQuery = '';
    Timer? debounceTimer;

    final tourn =
        ref.read(tournamentDetailsProvider(widget.tournamentId)).asData?.value;
    final availableRoles = getSportRoles(
        tourn?.sportId ?? '', tourn?.sportName ?? 'Cricket');
    final Map<String, SportRoleInfo> selectedRolesByUserId = {};

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Consumer(
              builder: (consumerCtx, ref, child) {
                final searchAsync =
                    ref.watch(playerSearchProvider(currentQuery));

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 16,
                right: 16,
                top: 20,
              ),
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.80,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Modal Header
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withAlpha(20),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.person_search_rounded,
                              color: AppColors.primary, size: 24),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Search Registered Player',
                                style: TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                              Text(
                                'Search by Name, Player ID (PX-IND-xxxxxx), or Mobile',
                                style: TextStyle(fontSize: 11, color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            debounceTimer?.cancel();
                            Navigator.pop(ctx);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Search Input Box
                    TextField(
                      controller: searchQueryController,
                      autofocus: true,
                      decoration: InputDecoration(
                        hintText: 'Type Name, PX-IND ID, or Mobile...',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: currentQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear_rounded),
                                onPressed: () {
                                  debounceTimer?.cancel();
                                  searchQueryController.clear();
                                  setModalState(() => currentQuery = '');
                                },
                              )
                            : null,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onChanged: (val) {
                        debounceTimer?.cancel();
                        debounceTimer =
                            Timer(const Duration(milliseconds: 250), () {
                          if (ctx.mounted) {
                            setModalState(() => currentQuery = val.trim());
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 12),

                    // Results List & Empty States
                    Expanded(
                      child: currentQuery.isEmpty
                          ? Center(
                              child: SingleChildScrollView(
                                child: Padding(
                                  padding: const EdgeInsets.all(24.0),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(16),
                                        decoration: BoxDecoration(
                                          color: AppColors.primary
                                              .withAlpha(20),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                            Icons.person_search_rounded,
                                            size: 48,
                                            color: AppColors.primary),
                                      ),
                                      const SizedBox(height: 16),
                                      const Text(
                                        'Type to Search Registered Players',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                            color: AppColors.primary),
                                      ),
                                      const SizedBox(height: 6),
                                      const Text(
                                        'Enter Name, PX-IND Player ID (e.g. PX-IND-787831), or Mobile number to search registered Playxera user accounts.',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                            fontSize: 12, color: Colors.grey),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            )
                          : searchAsync.when(
                              data: (players) {
                                if (players.isEmpty) {
                                  return Center(
                                    child: SingleChildScrollView(
                                      child: Padding(
                                        padding: const EdgeInsets.all(24.0),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            const Icon(
                                                Icons.no_accounts_outlined,
                                                size: 56,
                                                color: Colors.grey),
                                            const SizedBox(height: 12),
                                            const Text(
                                              'Player Not Found',
                                              style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 16),
                                              textAlign: TextAlign.center,
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              'No registered Playxera account matches "$currentQuery". Manual guest additions are strictly blocked.',
                                              style: const TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.grey),
                                              textAlign: TextAlign.center,
                                            ),
                                            const SizedBox(height: 16),
                                            ElevatedButton.icon(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    AppColors.primary,
                                                foregroundColor: Colors.white,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(20),
                                                ),
                                              ),
                                              icon: const Icon(
                                                  Icons.share_rounded,
                                                  size: 16),
                                              label: const Text(
                                                  'Invite Player to Playxera'),
                                              onPressed: () {
                                                Clipboard.setData(const ClipboardData(
                                                    text:
                                                        'Join me on Playxera! Register your account to participate in sports tournaments: https://playxera.com/app'));
                                                ScaffoldMessenger.of(context)
                                                    .showSnackBar(
                                                  const SnackBar(
                                                    content: Text(
                                                        'Invite link copied to clipboard! Share it with your teammate.'),
                                                    backgroundColor: Colors.green,
                                                  ),
                                                );
                                              },
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                }

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8.0),
                                child: Text(
                                  currentQuery.isEmpty
                                      ? 'Registered Playxera Players (${players.length}):'
                                      : 'Search Results for "$currentQuery" (${players.length}):',
                                  style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey),
                                ),
                              ),
                              Expanded(
                                child: ListView.builder(
                                  itemCount: players.length,
                                  itemBuilder: (modalCtx, index) {
                                    final p = players[index];
                                    final userId = (p['userId'] ?? p['id']).toString();
                                    final name = (p['name'] ??
                                            p['user']?['name'] ??
                                            'Registered Player')
                                        .toString();
                                    final playerCode = (p['playerCode'] ??
                                            'PX-IND-${userId.substring(0, 6).toUpperCase()}')
                                        .toString();
                                    final mobile = (p['mobile'] ??
                                            p['user']?['mobile'] ??
                                            '')
                                        .toString();

                                    final isAlreadyAdded = _rosterPlayers.any(
                                        (rp) => rp['userId'].toString() == userId);

                                    final selectedRole = selectedRolesByUserId[userId] ??
                                        availableRoles.firstWhere(
                                          (r) => r.role.toLowerCase() == (p['primaryPosition'] ?? p['role'] ?? '').toString().toLowerCase(),
                                          orElse: () => availableRoles.first,
                                        );

                                    return Card(
                                      margin: const EdgeInsets.only(bottom: 12),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        side: BorderSide(
                                          color: isAlreadyAdded
                                              ? Colors.green.withAlpha(100)
                                              : Colors.grey.withAlpha(40),
                                        ),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(12),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                CircleAvatar(
                                                  radius: 22,
                                                  backgroundColor: AppColors
                                                      .primary
                                                      .withAlpha(30),
                                                  child: Text(
                                                    name.isNotEmpty
                                                        ? name[0].toUpperCase()
                                                        : 'P',
                                                    style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: AppColors.primary,
                                                        fontSize: 18),
                                                  ),
                                                ),
                                                const SizedBox(width: 12),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment.start,
                                                    children: [
                                                      Row(
                                                        children: [
                                                          Expanded(
                                                            child: Text(
                                                              name,
                                                              style: const TextStyle(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                  fontSize: 15),
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                            ),
                                                          ),
                                                          Container(
                                                            padding:
                                                                const EdgeInsets
                                                                    .symmetric(
                                                                    horizontal: 8,
                                                                    vertical: 3),
                                                            decoration: BoxDecoration(
                                                              color: Colors.green
                                                                  .withAlpha(25),
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          10),
                                                              border: Border.all(
                                                                  color: Colors
                                                                      .green
                                                                      .withAlpha(
                                                                          100)),
                                                            ),
                                                            child: const Row(
                                                              mainAxisSize:
                                                                  MainAxisSize
                                                                      .min,
                                                              children: [
                                                                Icon(
                                                                    Icons
                                                                        .check_circle_rounded,
                                                                    size: 11,
                                                                    color: Colors
                                                                        .green),
                                                                SizedBox(
                                                                    width: 4),
                                                                Text(
                                                                  'Registered Player',
                                                                  style: TextStyle(
                                                                      fontSize: 10,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .bold,
                                                                      color: Colors
                                                                          .green),
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      const SizedBox(height: 4),
                                                      Row(
                                                        children: [
                                                          Container(
                                                            padding:
                                                                const EdgeInsets
                                                                    .symmetric(
                                                                    horizontal: 6,
                                                                    vertical: 2),
                                                            decoration: BoxDecoration(
                                                              color: AppColors
                                                                  .primary
                                                                  .withAlpha(20),
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          6),
                                                            ),
                                                            child: Text(
                                                              playerCode,
                                                              style: const TextStyle(
                                                                  fontSize: 11,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                  color: AppColors
                                                                      .primary),
                                                            ),
                                                          ),
                                                          if (mobile.isNotEmpty)
                                                            Text(
                                                              '•  $mobile',
                                                              style: const TextStyle(
                                                                  fontSize: 11,
                                                                  color: Colors
                                                                      .grey),
                                                            ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 10),
                                            const Divider(height: 1),
                                            const SizedBox(height: 10),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child:
                                                      DropdownButtonFormField<
                                                          SportRoleInfo>(
                                                    value: selectedRole,
                                                    isExpanded: true,
                                                    isDense: true,
                                                    decoration:
                                                        const InputDecoration(
                                                      labelText: 'Assign Role',
                                                      border:
                                                          OutlineInputBorder(),
                                                      contentPadding:
                                                          EdgeInsets.symmetric(
                                                              horizontal: 10,
                                                              vertical: 8),
                                                    ),
                                                    items:
                                                        availableRoles.map((r) {
                                                      return DropdownMenuItem<
                                                          SportRoleInfo>(
                                                        value: r,
                                                        child: Text(
                                                          '${r.icon} ${r.role}',
                                                          overflow:
                                                              TextOverflow
                                                                  .ellipsis,
                                                          style: const TextStyle(
                                                              fontSize: 12),
                                                        ),
                                                      );
                                                    }).toList(),
                                                    onChanged: (val) {
                                                      if (val != null) {
                                                        setModalState(() =>
                                                            selectedRolesByUserId[userId] = val);
                                                      }
                                                    },
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                ElevatedButton.icon(
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                    backgroundColor:
                                                        isAlreadyAdded
                                                            ? Colors.green
                                                            : AppColors.primary,
                                                    foregroundColor: Colors.white,
                                                    padding:
                                                        const EdgeInsets
                                                            .symmetric(
                                                            horizontal: 10,
                                                            vertical: 10),
                                                  ),
                                                  icon: Icon(
                                                      isAlreadyAdded
                                                          ? Icons.check_circle_rounded
                                                          : Icons.add_rounded,
                                                      size: 16),
                                                  label: Text(isAlreadyAdded
                                                      ? 'Added'
                                                      : 'Add'),
                                                  onPressed: isAlreadyAdded
                                                      ? null
                                                      : () {
                                                          setState(() {
                                                            _rosterPlayers.add({
                                                              'userId': userId,
                                                              'name': name,
                                                              'playerCode': playerCode,
                                                              'contactNo': mobile,
                                                              'role': selectedRole.role,
                                                              'icon': selectedRole.icon,
                                                            });
                                                          });
                                                          setModalState(() {});
                                                          ScaffoldMessenger.of(context)
                                                              .hideCurrentSnackBar();
                                                          ScaffoldMessenger.of(context)
                                                              .showSnackBar(
                                                            SnackBar(
                                                              content: Row(
                                                                children: [
                                                                  const Icon(
                                                                      Icons.check_circle,
                                                                      color: Colors.white,
                                                                      size: 18),
                                                                  const SizedBox(
                                                                      width: 8),
                                                                  Expanded(
                                                                    child: Text(
                                                                      'Added $name ($playerCode) as ${selectedRole.role}',
                                                                      style: const TextStyle(
                                                                          fontWeight:
                                                                              FontWeight.bold),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                              backgroundColor:
                                                                  Colors.green.shade700,
                                                              duration:
                                                                  const Duration(
                                                                      seconds: 2),
                                                              behavior:
                                                                  SnackBarBehavior
                                                                      .floating,
                                                            ),
                                                          );
                                                        },
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          );
                        },
                        loading: () =>
                            const Center(child: CircularProgressIndicator()),
                        error: (err, _) => Center(child: Text('Error: $err')),
                      ),
                    ),
                  ],
                ),
              ),
            );
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    if (!_hasPrefilledCaptainName && currentUser != null && currentUser.name.isNotEmpty) {
      _captainNameController.text = currentUser.name;
      _hasPrefilledCaptainName = true;
    }

    final asyncTourn =
        ref.watch(tournamentDetailsProvider(widget.tournamentId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Captain Team Registration'),
        centerTitle: true,
      ),
      body: asyncTourn.when(
        data: (tourn) {
          if (tourn == null) {
            return const Center(child: Text('Tournament details not found.'));
          }

          if (!_hasPrefilledHomeCity && tourn.city.isNotEmpty) {
            _homeLocationController.text = tourn.city;
            _hasPrefilledHomeCity = true;
          }

          final availableRoles =
              getSportRoles(tourn.sportId, tourn.sportName);
          final sportIcon = getSportIcon(tourn.sportId, tourn.sportName);

          return SingleChildScrollView(
            padding: AppSpacing.insetAllMd,
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Banner Card
                  Container(
                    width: double.infinity,
                    padding: AppSpacing.insetAllMd,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primary,
                          AppColors.primary.withAlpha(200),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withAlpha(40),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withAlpha(40),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      sportIcon,
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        tourn.sportName.toUpperCase(),
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.primaryGreen,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'Entry: ₹${tourn.entryFee}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          tourn.name,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Max Teams: ${tourn.maxParticipants} • Location: ${tourn.location}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white70,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.black.withAlpha(50),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.verified_user_rounded,
                                  size: 16, color: Colors.greenAccent),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'PLAYXERA POLICY: Only registered users with verified Player IDs can be added to team rosters.',
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  AppSpacing.gapLg,

                  // Section 1: Team Profile
                  Row(
                    children: [
                      const Icon(Icons.shield_rounded, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text('1. Team Information', style: AppTypography.h2),
                      ),
                    ],
                  ),
                  AppSpacing.gapSm,
                  Card(
                    child: Padding(
                      padding: AppSpacing.insetAllMd,
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _teamNameController,
                            decoration: const InputDecoration(
                              labelText: 'Team Name *',
                              hintText: 'e.g. Jaipur Strikers XI',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.shield_outlined),
                            ),
                            validator: (val) =>
                                (val == null || val.trim().isEmpty)
                                    ? 'Team name is required'
                                    : null,
                          ),
                          AppSpacing.gapMd,
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Captain Name * (First / Left)
                              Expanded(
                                child: TextFormField(
                                  controller: _captainNameController,
                                  decoration: const InputDecoration(
                                    labelText: 'Captain Name *',
                                    hintText: 'e.g. Rahul Sharma',
                                    border: OutlineInputBorder(),
                                    prefixIcon: Icon(Icons.person_outlined),
                                  ),
                                  validator: (val) =>
                                      (val == null || val.trim().isEmpty)
                                          ? 'Captain name is required'
                                          : null,
                                ),
                              ),
                              const SizedBox(width: 10),
                              // Home City / Location (Second / Right) with Autocomplete
                              Expanded(
                                child: LayoutBuilder(
                                  builder: (context, constraints) {
                                    return RawAutocomplete<String>(
                                      focusNode: _cityFocusNode,
                                      textEditingController:
                                          _homeLocationController,
                                      optionsBuilder:
                                          (TextEditingValue textEditingValue) {
                                        if (textEditingValue.text.isEmpty) {
                                          return kIndianCities;
                                        }
                                        return kIndianCities.where((String city) =>
                                            city.toLowerCase().contains(
                                                textEditingValue.text
                                                    .toLowerCase()));
                                      },
                                      onSelected: (String selection) {
                                        _homeLocationController.text =
                                            selection;
                                      },
                                      fieldViewBuilder: (context, controller,
                                          focusNode, onEditingComplete) {
                                        return TextFormField(
                                          controller: controller,
                                          focusNode: focusNode,
                                          decoration: const InputDecoration(
                                            labelText: 'Home City / Location',
                                            border: OutlineInputBorder(),
                                            prefixIcon: Icon(
                                                Icons.location_on_outlined),
                                          ),
                                        );
                                      },
                                      optionsViewBuilder:
                                          (context, onSelected, options) {
                                        return Align(
                                          alignment: Alignment.topLeft,
                                          child: Material(
                                            elevation: 4,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            child: Container(
                                              width: constraints.maxWidth,
                                              constraints: const BoxConstraints(
                                                  maxHeight: 200),
                                              decoration: BoxDecoration(
                                                color:
                                                    Theme.of(context).cardColor,
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              child: ListView.builder(
                                                padding: EdgeInsets.zero,
                                                shrinkWrap: true,
                                                itemCount: options.length,
                                                itemBuilder:
                                                    (BuildContext context,
                                                        int index) {
                                                  final String option =
                                                      options.elementAt(index);
                                                  return ListTile(
                                                    dense: true,
                                                    leading: const Icon(
                                                        Icons
                                                            .location_city_rounded,
                                                        size: 16,
                                                        color:
                                                            AppColors.primary),
                                                    title: Text(option,
                                                        style: const TextStyle(
                                                            fontSize: 13,
                                                            fontWeight:
                                                                FontWeight
                                                                    .w600)),
                                                    onTap: () =>
                                                        onSelected(option),
                                                  );
                                                },
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  AppSpacing.gapLg,

                  // Section 2: Team Roster & Registered Player Selection
                  Row(
                    children: [
                      const Icon(Icons.groups_rounded,
                          color: AppColors.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 6,
                          children: [
                            Text('2. Team Members', style: AppTypography.h2),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withAlpha(20),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${_rosterPlayers.length} Players',
                                style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary),
                              ),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                        ),
                        icon: const Icon(Icons.person_add_alt_1_rounded,
                            size: 16),
                        label: const Text('+ Add Player'),
                        onPressed: _showSearchAndAddPlayerModal,
                      ),
                    ],
                  ),
                  AppSpacing.gapSm,

                  if (_rosterPlayers.isEmpty)
                    Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: AppColors.primary.withAlpha(80),
                          width: 1.5,
                        ),
                      ),
                      color: AppColors.primary.withAlpha(8),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: _showSearchAndAddPlayerModal,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 24),
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withAlpha(30),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.person_search_rounded,
                                  size: 32,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(height: 10),
                              const Text(
                                'Tap Here to Search & Add Players',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                '1-Tap to search registered Playxera accounts by Name or PX-IND Player ID.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontSize: 12, color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else ...[
                    // Roster List View
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _rosterPlayers.length,
                      itemBuilder: (context, index) {
                        final p = _rosterPlayers[index];
                        final roleName = p['role'] ?? 'Player';
                        final playerCode = p['playerCode'] ?? '';
                        final matchedRole = availableRoles.firstWhere(
                          (r) => r.role == roleName,
                          orElse: () => SportRoleInfo(
                              role: roleName,
                              icon: '🏃',
                              description: 'Team Player'),
                        );

                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 18,
                                  backgroundColor:
                                      AppColors.primary.withAlpha(30),
                                  child: Text(
                                    '${index + 1}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              p['name'] ?? 'Player Name',
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 15,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          const Icon(Icons.check_circle_rounded,
                                              size: 14, color: Colors.green),
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 2,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: AppColors.primary
                                                  .withAlpha(20),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              playerCode,
                                              style: const TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.bold,
                                                  color: AppColors.primary),
                                            ),
                                          ),
                                          PopupMenuButton<SportRoleInfo>(
                                            tooltip: 'Change Player Category/Role',
                                            initialValue: matchedRole,
                                            onSelected: (newRole) {
                                              setState(() {
                                                p['role'] = newRole.role;
                                                p['icon'] = newRole.icon;
                                              });
                                            },
                                            itemBuilder: (ctx) => availableRoles.map((r) => PopupMenuItem(
                                              value: r,
                                              child: Row(
                                                children: [
                                                  Text(r.icon, style: const TextStyle(fontSize: 14)),
                                                  const SizedBox(width: 8),
                                                  Text(r.role, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                                                  const SizedBox(width: 4),
                                                  Text('(${r.description})', style: const TextStyle(fontSize: 10, color: Colors.grey)),
                                                ],
                                              ),
                                            )).toList(),
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(
                                                  horizontal: 8, vertical: 3),
                                              decoration: BoxDecoration(
                                                color: AppColors.primary,
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Text(matchedRole.icon,
                                                      style: const TextStyle(
                                                          fontSize: 11)),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    roleName,
                                                    style: const TextStyle(
                                                      fontSize: 10,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 2),
                                                  const Icon(Icons.arrow_drop_down, color: Colors.white, size: 14),
                                                ],
                                              ),
                                            ),
                                          ),
                                          if (p['contactNo'] != null &&
                                              p['contactNo']
                                                  .toString()
                                                  .isNotEmpty)
                                            Text(
                                              '• ${p['contactNo']}',
                                              style: const TextStyle(
                                                  fontSize: 11,
                                                  color: Colors.grey),
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline,
                                      color: Colors.red, size: 20),
                                  onPressed: () {
                                    setState(() {
                                      _rosterPlayers.removeAt(index);
                                    });
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                  AppSpacing.gapLg,

                  // Section 3: Tournament Rules & Regulations
                  Row(
                    children: [
                      const Icon(Icons.gavel_rounded, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text('3. Tournament Rules & Regulations', style: AppTypography.h2),
                      ),
                    ],
                  ),
                  AppSpacing.gapSm,
                  Card(
                    child: Padding(
                      padding: AppSpacing.insetAllMd,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Official Rules & Playing Conditions:',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withAlpha(15),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.primary.withAlpha(40)),
                            ),
                            child: Text(
                              tourn.rulesSummary.isNotEmpty
                                  ? tourn.rulesSummary
                                  : '• Standard official tournament rules apply.\n• All players must present valid verified PlayXera IDs.\n• Unsportsmanlike conduct leads to team disqualification.',
                              style: const TextStyle(fontSize: 12, height: 1.4),
                            ),
                          ),
                          const SizedBox(height: 10),
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            value: _agreedToRules,
                            title: const Text(
                              'I have read and agree to comply with all official tournament rules & regulations.',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                            activeColor: AppColors.primaryGreen,
                            onChanged: (val) {
                              setState(() {
                                _agreedToRules = val ?? false;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  AppSpacing.gapLg,

                  // 4. Registration Fee & Payment Summary
                  Row(
                    children: [
                      const Icon(Icons.payments_rounded, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text('4. Registration Fee & Payment',
                            style: AppTypography.h2),
                      ),
                    ],
                  ),
                  AppSpacing.gapSm,
                  Card(
                    elevation: 1,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: AppColors.primary.withAlpha(50)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Tournament Team Entry Fee',
                                style: TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSecondary),
                              ),
                              Text(
                                tourn.entryFee > 0
                                    ? '₹${tourn.entryFee}'
                                    : 'FREE',
                                style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Organizer Platform & Processing',
                                style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary),
                              ),
                              Text(
                                'Included',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF16A34A),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Total Payable Amount',
                                style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold),
                              ),
                              Text(
                                tourn.entryFee > 0
                                    ? '₹${tourn.entryFee}'
                                    : '₹0 (Free)',
                                style: AppTypography.h3.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                          if (tourn.entryFee > 0) ...[
                            const SizedBox(height: 12),
                            Consumer(
                              builder: (context, ref, _) {
                                final walletAsync = ref.watch(userWalletProvider);
                                final currentWallet = walletAsync.asData?.value;
                                final balance = currentWallet?.balance ?? 0.0;
                                final hasEnough = balance >= tourn.entryFee;
                                final shortfall = tourn.entryFee - balance;

                                return Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: hasEnough
                                        ? Colors.green.shade50
                                        : Colors.amber.shade50,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: hasEnough
                                          ? Colors.green.shade200
                                          : Colors.amber.shade300,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        hasEnough
                                            ? Icons.account_balance_wallet_rounded
                                            : Icons.warning_amber_rounded,
                                        color: hasEnough
                                            ? Colors.green.shade700
                                            : Colors.amber.shade900,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Playxera Wallet Balance: ₹${balance.toStringAsFixed(2)}',
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                                color: hasEnough
                                                    ? Colors.green.shade900
                                                    : Colors.amber.shade900,
                                              ),
                                            ),
                                            Text(
                                              hasEnough
                                                  ? 'Sufficient balance. Fast 1-tap checkout enabled.'
                                                  : 'Shortfall of ₹${shortfall.toStringAsFixed(2)}. Tap button to Top-Up & Pay.',
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: hasEnough
                                                    ? Colors.green.shade700
                                                    : Colors.amber.shade800,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  AppSpacing.gapLg,

                  if (!tourn.isRegistrationOpen) ...[
                    Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.withAlpha(25),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.red.withAlpha(100)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.block_rounded, color: Colors.red),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              tourn.isRegistrationFull
                                  ? 'Registration Closed: Maximum team capacity (${tourn.maxTeams} teams) reached.'
                                  : 'Registration Closed: This tournament is no longer open for team registrations.',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.red,
                                  fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // Submit Registration Button with Wallet State
                  Consumer(
                    builder: (context, ref, _) {
                      final walletAsync = ref.watch(userWalletProvider);
                      final currentWallet = walletAsync.asData?.value;
                      final balance = currentWallet?.balance ?? 0.0;
                      final hasEnough =
                          tourn.entryFee == 0 || balance >= tourn.entryFee;
                      final shortfall =
                          (currentWallet != null && !hasEnough)
                              ? tourn.entryFee - balance
                              : 0.0;

                      return SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: tourn.isRegistrationOpen
                                ? ((tourn.entryFee > 0 && !hasEnough)
                                    ? AppColors.primary.withAlpha(220)
                                    : AppColors.primary)
                                : Colors.grey,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: _isSubmitting
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Icon(
                                  !tourn.isRegistrationOpen
                                      ? Icons.block_rounded
                                      : (tourn.entryFee == 0
                                          ? Icons.send_rounded
                                          : (hasEnough
                                              ? Icons.account_balance_wallet_rounded
                                              : Icons.add_circle_outline_rounded)),
                                ),
                          label: Text(
                            _isSubmitting
                                ? 'Processing Registration...'
                                : (tourn.isRegistrationFull
                                    ? 'Registration Full (${tourn.maxTeams}/${tourn.maxTeams})'
                                    : (!tourn.isRegistrationOpen
                                        ? 'Registration Closed'
                                        : (tourn.entryFee == 0
                                            ? 'Submit Registration (Free)'
                                            : (hasEnough
                                                ? 'Pay ₹${tourn.entryFee} via Wallet & Register'
                                                : 'Add ₹${shortfall.toStringAsFixed(0)} to Wallet & Pay')))),
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                          onPressed: (_isSubmitting || !tourn.isRegistrationOpen)
                              ? null
                              : () => _handleRegistrationSubmit(tourn),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Future<void> _handleRegistrationSubmit(Tournament tourn) async {
    if (!_formKey.currentState!.validate()) return;

    if (!_agreedToRules) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Please check the box to agree to official tournament rules & regulations.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_rosterPlayers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Please add at least 1 registered Playxera player to your team roster.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final totalFee = tourn.entryFee.toDouble();

    // If entry fee > 0, check Wallet PIN first!
    if (totalFee > 0) {
      final pinOk = await WalletPinDialog.promptPinIfRequired(
        context,
        ref,
        amount: totalFee,
        title: 'Authorize Tournament Registration',
        subtitle: 'Enter your 4-digit PIN to pay entry fee for ${tourn.name}',
      );
      if (!pinOk) {
        return;
      }
      if (!mounted) return;

      final currentWallet = ref.read(userWalletProvider).asData?.value;
      if (currentWallet != null && currentWallet.balance < totalFee) {
        await TopUpAndPaySheet.show(
          context,
          requiredAmount: totalFee,
          currentBalance: currentWallet.balance,
          referenceId: 'tourn_${widget.tournamentId}',
          referenceType: 'TOURNAMENT_REGISTRATION',
          description: 'Tournament Registration Fee - ${tourn.name}',
          onSuccess: (paymentTransactionId) async {
            await _executeRegistration(
              tourn: tourn,
              paymentMethod: 'WALLET_TOPUP',
              paymentTransactionId: paymentTransactionId,
              amountPaid: totalFee,
            );
          },
        );
        return;
      }

      // Direct wallet deduction
      setState(() => _isSubmitting = true);
      try {
        final walletTxn = await ref.read(walletActionsProvider).payFromWallet(
          amount: totalFee,
          referenceId: 'tourn_${widget.tournamentId}',
          referenceType: 'TOURNAMENT_REGISTRATION',
          description: 'Tournament Registration - ${tourn.name}',
        );
        final txnId = walletTxn['transactionId']?.toString() ??
            'txn_tourn_${DateTime.now().millisecondsSinceEpoch}';
        ref.invalidate(userWalletProvider);

        await _executeRegistration(
          tourn: tourn,
          paymentMethod: 'WALLET',
          paymentTransactionId: txnId,
          amountPaid: totalFee,
        );
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Wallet payment failed: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } finally {
        if (mounted) setState(() => _isSubmitting = false);
      }
      return;
    }

    // Free tournament: directly register
    setState(() => _isSubmitting = true);
    try {
      await _executeRegistration(
        tourn: tourn,
        paymentMethod: 'FREE',
        paymentTransactionId: null,
        amountPaid: 0.0,
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _executeRegistration({
    required Tournament tourn,
    required String paymentMethod,
    required String? paymentTransactionId,
    required double amountPaid,
  }) async {
    try {
      final remoteDs = ref.read(tournamentRemoteDataSourceProvider);
      final playerIds = _rosterPlayers
          .map((p) => p['userId'].toString())
          .where((id) => id.isNotEmpty)
          .toList();

      await remoteDs.registerCaptainTeam(
        tournamentId: widget.tournamentId,
        teamName: _teamNameController.text.trim(),
        captainName: _captainNameController.text.trim(),
        homeLocation: _homeLocationController.text.trim(),
        playerUserIds: playerIds,
        rosterDetails: _rosterPlayers,
        paymentMethod: paymentMethod,
        paymentTransactionId: paymentTransactionId,
        amountPaid: amountPaid,
      );

      ref.invalidate(myRegistrationsProvider);
      ref.invalidate(tournamentDetailsProvider(widget.tournamentId));
      ref.invalidate(organizerDashboardDataProvider);
      ref.invalidate(organizerRegistrationsProvider);
      ref.invalidate(approvedTeamsProvider(widget.tournamentId));
      ref.invalidate(userWalletProvider);
      ref.invalidate(walletTransactionsProvider);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            amountPaid > 0
                ? 'Registration & Entry Fee of ₹${amountPaid.toStringAsFixed(0)} paid successfully! Team is registered.'
                : 'Team "${_teamNameController.text.trim()}" registration submitted! Status: PENDING_APPROVAL',
          ),
          backgroundColor: Colors.green,
        ),
      );

      context.pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Registration failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
