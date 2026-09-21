import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../providers/tournament_providers.dart';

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
      SportRoleInfo(
          role: 'Half Back', icon: '🏃', description: 'Midfield Line'),
      SportRoleInfo(
          role: 'Forward / Striker', icon: '🏑', description: 'Attacking Line'),
    ];
  }

  return const [
    SportRoleInfo(
        role: 'Captain', icon: '👑', description: 'Team Leader & Captain'),
    SportRoleInfo(
        role: 'Main Player', icon: '🏃', description: 'Starting Lineup Player'),
    SportRoleInfo(
        role: 'Substitute', icon: '🔄', description: 'Bench / Reserve Player'),
  ];
}

final registeredPlayersProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final dioClient = DioClient(SecureStorageService());
  final apiClient = ApiClient(dioClient);
  try {
    final res = await apiClient.get('/players');
    if (res is Map && res['data'] is List) {
      return (res['data'] as List)
          .whereType<Map>()
          .map((m) => Map<String, dynamic>.from(m))
          .toList();
    }
  } catch (_) {}
  return [];
});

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
  final _logoController = TextEditingController(text: '🛡️');

  final List<Map<String, dynamic>> _selectedPlayers = [];
  final List<Map<String, dynamic>> _customRosterPlayers = [];
  bool _isSubmitting = false;

  @override
  void dispose() {
    _teamNameController.dispose();
    _homeLocationController.dispose();
    _logoController.dispose();
    super.dispose();
  }

  void _showAddPlayerDialog(
      {Map<String, dynamic>? editPlayer, int? editIndex}) {
    final nameCtrl =
        TextEditingController(text: editPlayer?['name']?.toString() ?? '');
    final phoneCtrl =
        TextEditingController(text: editPlayer?['contactNo']?.toString() ?? '');
    final ageCtrl = TextEditingController(
        text: editPlayer?['age']?.toString() ?? '22');

    final tourn =
        ref.read(tournamentDetailsProvider(widget.tournamentId)).asData?.value;
    final availableRoles = getSportRoles(
        tourn?.sportId ?? '', tourn?.sportName ?? 'Cricket');

    SportRoleInfo selectedRoleInfo = availableRoles.firstWhere(
      (r) => r.role == editPlayer?['role'],
      orElse: () => availableRoles.first,
    );

    final dialogFormKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(20),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.person_add_alt_1_rounded,
                        color: AppColors.primary, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      editIndex == null
                          ? 'Add ${tourn?.sportName ?? ''} Player'
                          : 'Edit Player Details',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Form(
                  key: dialogFormKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextFormField(
                        controller: nameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Player Full Name *',
                          hintText: 'e.g. Suresh Kumar',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.person_outline_rounded),
                        ),
                        validator: (val) => (val == null || val.trim().isEmpty)
                            ? 'Player name is required'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: phoneCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Contact / Mobile Number *',
                          hintText: '+91 98290 12345',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.phone_outlined),
                        ),
                        validator: (val) => (val == null || val.trim().isEmpty)
                            ? 'Contact number is required'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: ageCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Player Age *',
                          hintText: 'e.g. 23',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.cake_outlined),
                        ),
                        validator: (val) => (val == null || val.trim().isEmpty)
                            ? 'Age is required'
                            : null,
                      ),
                      const SizedBox(height: 12),

                      // Sport Role Dropdown with Descriptions
                      const Text(
                        'Select Position / Role for Game:',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey),
                      ),
                      const SizedBox(height: 4),
                      DropdownButtonFormField<SportRoleInfo>(
                        isExpanded: true,
                        isDense: true,
                        value: selectedRoleInfo,
                        decoration: const InputDecoration(
                          labelText: 'Role / Position',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.sports_rounded),
                          contentPadding: EdgeInsets.symmetric(
                              horizontal: 12, vertical: 12),
                        ),
                        items: availableRoles.map((roleObj) {
                          return DropdownMenuItem<SportRoleInfo>(
                            value: roleObj,
                            child: Text(
                              '${roleObj.icon}  ${roleObj.role} — ${roleObj.description}',
                              style: const TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w600),
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        selectedItemBuilder: (context) {
                          return availableRoles.map((roleObj) {
                            return Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                '${roleObj.icon}  ${roleObj.role}',
                                style: const TextStyle(
                                    fontSize: 13, fontWeight: FontWeight.bold),
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList();
                        },
                        onChanged: (val) {
                          if (val != null) {
                            setDialogState(() => selectedRoleInfo = val);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    if (dialogFormKey.currentState!.validate()) {
                      final playerData = {
                        'name': nameCtrl.text.trim(),
                        'contactNo': phoneCtrl.text.trim(),
                        'age': int.tryParse(ageCtrl.text.trim()) ?? 22,
                        'role': selectedRoleInfo.role,
                        'icon': selectedRoleInfo.icon,
                      };

                      setState(() {
                        if (editIndex != null) {
                          _customRosterPlayers[editIndex] = playerData;
                        } else {
                          _customRosterPlayers.add(playerData);
                        }
                      });
                      Navigator.pop(ctx);
                    }
                  },
                  child: Text(editIndex == null ? 'Save Player' : 'Update Player'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tournAsync =
        ref.watch(tournamentDetailsProvider(widget.tournamentId));
    final playersAsync = ref.watch(registeredPlayersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Captain Team Registration'),
      ),
      body: tournAsync.when(
        data: (tourn) {
          if (tourn == null) {
            return const Center(child: Text('Tournament not found.'));
          }

          final availableRoles =
              getSportRoles(tourn.sportId, tourn.sportName);

          return SingleChildScrollView(
            padding: AppSpacing.insetAllMd,
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Banner & Tournament Context Header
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
                            Container(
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
                                    availableRoles.isNotEmpty
                                        ? availableRoles.first.icon
                                        : '🏆',
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    tourn.sportName.toUpperCase(),
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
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
                              Icon(Icons.info_outline_rounded,
                                  size: 16, color: Colors.amber),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Team registration requires organizer approval. Ensure all player details are accurate.',
                                  style: TextStyle(
                                      fontSize: 11, color: Colors.white),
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
                      Text('1. Team Information', style: AppTypography.h2),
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
                            children: [
                              Expanded(
                                flex: 3,
                                child: TextFormField(
                                  controller: _homeLocationController,
                                  decoration: const InputDecoration(
                                    labelText: 'Home City / Location',
                                    border: OutlineInputBorder(),
                                    prefixIcon:
                                        Icon(Icons.location_on_outlined),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                flex: 2,
                                child: TextFormField(
                                  controller: _logoController,
                                  decoration: const InputDecoration(
                                    labelText: 'Team Logo Emoji',
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  AppSpacing.gapLg,

                  // Section 2: Registered PlayXera Users (Optional)
                  Row(
                    children: [
                      const Icon(Icons.person_search_rounded,
                          color: AppColors.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '2. Registered PlayXera Users (Optional)',
                          style: AppTypography.h2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    'Quickly select existing registered user profiles',
                    style: AppTypography.caption,
                  ),
                  AppSpacing.gapSm,
                  playersAsync.when(
                    data: (players) {
                      if (players.isEmpty) {
                        return Container(
                          padding: AppSpacing.insetAllSm,
                          decoration: BoxDecoration(
                            color: theme.cardTheme.color,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'No other registered profiles found. Add custom team players in Section 3 below.',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        );
                      }

                      return Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: players.map((p) {
                          final userId = (p['userId'] ?? p['id']).toString();
                          final userName = (p['user']?['name'] ??
                                  p['name'] ??
                                  'Player')
                              .toString();
                          final isSelected = _selectedPlayers.any((sp) =>
                              (sp['userId'] ?? sp['id']).toString() == userId);

                          return FilterChip(
                            label: Text(userName),
                            avatar: isSelected
                                ? const Icon(Icons.check, size: 16)
                                : null,
                            selected: isSelected,
                            onSelected: (sel) {
                              setState(() {
                                if (sel) {
                                  _selectedPlayers.add(p);
                                } else {
                                  _selectedPlayers.removeWhere((sp) =>
                                      (sp['userId'] ?? sp['id']).toString() ==
                                      userId);
                                }
                              });
                            },
                          );
                        }).toList(),
                      );
                    },
                    loading: () => const CircularProgressIndicator(),
                    error: (_, __) => const SizedBox(),
                  ),
                  AppSpacing.gapLg,

                  // Section 3: Team Roster & Player Details
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(Icons.groups_rounded,
                                color: AppColors.primary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '3. Team Roster & Roles',
                                style: AppTypography.h2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                        ),
                        icon: const Icon(Icons.person_add_alt_1_rounded,
                            size: 18),
                        label: const Text('+ Add Player'),
                        onPressed: _showAddPlayerDialog,
                      ),
                    ],
                  ),
                  Text(
                    'Specify Player Name, Contact No, Age, and ${tourn.sportName} Role',
                    style: AppTypography.caption,
                  ),
                  AppSpacing.gapSm,

                  if (_customRosterPlayers.isEmpty && _selectedPlayers.isEmpty)
                    Card(
                      child: Padding(
                        padding: AppSpacing.insetAllLg,
                        child: Column(
                          children: [
                            const Icon(Icons.badge_outlined,
                                size: 48, color: Colors.orange),
                            AppSpacing.gapSm,
                            const Text(
                              'No Players Added to Roster Yet',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.orange),
                            ),
                            AppSpacing.gapXs,
                            Text(
                              'Click "+ Add Player" above to enter Player Name, Contact Number, Age, and role (e.g., ${availableRoles.map((r) => r.role).take(3).join(', ')}).',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    )
                  else ...[
                    // Custom Roster List View
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _customRosterPlayers.length,
                      itemBuilder: (context, index) {
                        final p = _customRosterPlayers[index];
                        final roleName = p['role'] ?? 'Player';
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
                                      Text(
                                        p['name'] ?? 'Player Name',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 2,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(Icons.phone_outlined,
                                                  size: 11,
                                                  color: Colors.grey),
                                              const SizedBox(width: 3),
                                              Text(
                                                p['contactNo'] ?? '-',
                                                style: const TextStyle(
                                                    fontSize: 11,
                                                    color: Colors.grey),
                                              ),
                                            ],
                                          ),
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(Icons.cake_outlined,
                                                  size: 11,
                                                  color: Colors.grey),
                                              const SizedBox(width: 3),
                                              Text(
                                                'Age: ${p['age'] ?? '-'}',
                                                style: const TextStyle(
                                                    fontSize: 11,
                                                    color: Colors.grey),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(matchedRole.icon,
                                          style: const TextStyle(fontSize: 12)),
                                      const SizedBox(width: 4),
                                      Text(
                                        roleName,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined,
                                      color: AppColors.primary, size: 20),
                                  onPressed: () => _showAddPlayerDialog(
                                      editPlayer: p, editIndex: index),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline,
                                      color: Colors.red, size: 20),
                                  onPressed: () {
                                    setState(() {
                                      _customRosterPlayers.removeAt(index);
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

                  // Submit Registration Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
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
                          : const Icon(Icons.send_rounded),
                      label: Text(
                        _isSubmitting
                            ? 'Submitting Registration...'
                            : 'Submit Registration',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      onPressed: _isSubmitting ? null : _submitRegistration,
                    ),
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

  Future<void> _submitRegistration() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final remoteDs = ref.read(tournamentRemoteDataSourceProvider);
      final playerIds = _selectedPlayers
          .map((p) => (p['userId'] ?? p['id']).toString())
          .toList();

      final combinedRoster = [
        ..._selectedPlayers.map((p) => {
              'name': (p['user']?['name'] ?? p['name'] ?? 'Player').toString(),
              'contactNo':
                  (p['phone'] ?? p['user']?['mobile'] ?? '').toString(),
              'age': p['age'] ?? 22,
              'role': p['role'] ?? 'Player',
              'userId': (p['userId'] ?? p['id']).toString(),
            }),
        ..._customRosterPlayers,
      ];

      await remoteDs.registerCaptainTeam(
        tournamentId: widget.tournamentId,
        teamName: _teamNameController.text.trim(),
        logo: _logoController.text.trim(),
        homeLocation: _homeLocationController.text.trim(),
        playerUserIds: playerIds,
        rosterDetails: combinedRoster,
      );

      ref.invalidate(myRegistrationsProvider);
      ref.invalidate(tournamentDetailsProvider(widget.tournamentId));

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Team "${_teamNameController.text.trim()}" registration submitted! Status: PENDING_APPROVAL',
          ),
          backgroundColor: Colors.orange,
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
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }
}
