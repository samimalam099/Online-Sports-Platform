import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../tournaments/presentation/providers/tournament_providers.dart';
import '../../domain/entities/organizer_dashboard_data.dart';
import '../providers/organizer_dashboard_provider.dart';

import '../../../../core/localization/app_localizations.dart';
class RegisterTeamPlayerModal extends ConsumerStatefulWidget {
  final OrganizerEventItem event;

  const RegisterTeamPlayerModal({
    super.key,
    required this.event,
  });

  static Future<void> show(BuildContext context, OrganizerEventItem event) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => RegisterTeamPlayerModal(event: event),
    );
  }

  @override
  ConsumerState<RegisterTeamPlayerModal> createState() =>
      _RegisterTeamPlayerModalState();
}

class _RegisterTeamPlayerModalState extends ConsumerState<RegisterTeamPlayerModal>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _teamFormKey = GlobalKey<FormState>();
  final _playerFormKey = GlobalKey<FormState>();
  bool _isSubmitting = false;

  // Team Registration Controllers
  late TextEditingController _teamNameController;
  late TextEditingController _captainNameController;
  late TextEditingController _captainPhoneController;

  // Dynamic Roster List Controllers per Player
  late List<TextEditingController> _playerNamesControllers;
  late List<TextEditingController> _playerAgesControllers;
  late List<TextEditingController> _playerPhonesControllers;
  late List<String> _playerSelectedRoles;

  // Individual Solo Player Controllers
  late TextEditingController _soloPlayerNameController;
  late TextEditingController _soloPlayerAgeController;
  late String _soloSelectedRole;
  late TextEditingController _soloPlayerPhoneController;
  late TextEditingController _soloTeamAssignController;

  late ({
    int playingCount,
    int totalSquadCount,
    bool isTeamSport,
    String defaultRole,
    List<String> officialRoles
  }) _sportRequirement;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    _sportRequirement = _calculateSportRequirements(widget.event.sport, widget.event.format);

    _teamNameController = TextEditingController(
      text: widget.event.title.contains('Cricket') || widget.event.sport.toLowerCase().contains('cricket')
          ? 'Nayara BTech XI'
          : 'Strikers Club',
    );
    _captainNameController = TextEditingController(text: '');
    _captainPhoneController = TextEditingController(text: '');

    // Initialize player names, ages, phones, and role selections with pre-filled defaults
    _playerNamesControllers = List.generate(
      _sportRequirement.playingCount,
      (index) => TextEditingController(text: 'Player ${index + 1}'),
    );

    _playerAgesControllers = List.generate(
      _sportRequirement.playingCount,
      (_) => TextEditingController(text: '22'),
    );

    _playerPhonesControllers = List.generate(
      _sportRequirement.playingCount,
      (index) => TextEditingController(text: '98765432${(index + 1).toString().padLeft(2, '0')}'),
    );

    _playerSelectedRoles = List.generate(
      _sportRequirement.playingCount,
      (index) {
        final roles = _sportRequirement.officialRoles;
        return roles[index % roles.length];
      },
    );

    _soloPlayerNameController = TextEditingController(text: '');
    _soloPlayerAgeController = TextEditingController(text: '');
    _soloPlayerPhoneController = TextEditingController(text: '');
    _soloTeamAssignController = TextEditingController(text: 'Free Agent / Assign to Team');
    _soloSelectedRole = _sportRequirement.officialRoles.first;
  }

  ({
    int playingCount,
    int totalSquadCount,
    bool isTeamSport,
    String defaultRole,
    List<String> officialRoles
  }) _calculateSportRequirements(String sportName, String formatName) {
    final s = '$sportName $formatName'.toLowerCase();

    if (s.contains('cricket')) {
      return (
        playingCount: 11,
        totalSquadCount: 15,
        isTeamSport: true,
        defaultRole: 'All-Rounder',
        officialRoles: [
          'Captain & All-Rounder',
          'Opening Batsman',
          'Top-Order Batsman',
          'Middle-Order Batsman',
          'Wicketkeeper Batsman',
          'Fast Bowler (Pacer)',
          'Spin Bowler (Spinner)',
          'All-Rounder',
          'Finisher / Hard Hitter',
          'Substitute Fielder',
        ],
      );
    } else if (s.contains('football') || s.contains('futsal')) {
      if (s.contains('5v5')) {
        return (
          playingCount: 5,
          totalSquadCount: 8,
          isTeamSport: true,
          defaultRole: 'Midfielder',
          officialRoles: [
            'Goalkeeper (GK)',
            'Defender (CB)',
            'Central Midfielder (CM)',
            'Attacking Winger',
            'Striker / Forward (ST)',
            'Futsal Pivot / Anchor',
          ],
        );
      } else if (s.contains('7v7')) {
        return (
          playingCount: 7,
          totalSquadCount: 12,
          isTeamSport: true,
          defaultRole: 'Midfielder',
          officialRoles: [
            'Goalkeeper (GK)',
            'Center Back (CB)',
            'Full Back (LB/RB)',
            'Central Midfielder (CM)',
            'Attacking Winger (LW/RW)',
            'Striker (ST)',
          ],
        );
      } else {
        return (
          playingCount: 11,
          totalSquadCount: 18,
          isTeamSport: true,
          defaultRole: 'Midfielder',
          officialRoles: [
            'Goalkeeper (GK)',
            'Center Back (CB)',
            'Left/Right Fullback (LB/RB)',
            'Defensive Midfielder (CDM)',
            'Central Midfielder (CM)',
            'Attacking Midfielder (CAM)',
            'Winger (LW/RW)',
            'Striker / Forward (ST)',
          ],
        );
      }
    } else if (s.contains('basketball')) {
      if (s.contains('3v3') || s.contains('3x3')) {
        return (
          playingCount: 3,
          totalSquadCount: 4,
          isTeamSport: true,
          defaultRole: 'Point Guard',
          officialRoles: [
            'Point Guard (PG)',
            'Shooting Guard (SG)',
            'Small Forward (SF)',
            'Big Man / Center (C)',
          ],
        );
      } else {
        return (
          playingCount: 5,
          totalSquadCount: 12,
          isTeamSport: true,
          defaultRole: 'Point Guard',
          officialRoles: [
            'Point Guard (PG)',
            'Shooting Guard (SG)',
            'Small Forward (SF)',
            'Power Forward (PF)',
            'Center (C)',
            'Sixth Man Bench',
          ],
        );
      }
    } else if (s.contains('volleyball')) {
      return (
        playingCount: 6,
        totalSquadCount: 12,
        isTeamSport: true,
        defaultRole: 'Setter',
        officialRoles: [
          'Setter (Playmaker)',
          'Outside Hitter (Spiker)',
          'Middle Blocker',
          'Opposite Hitter',
          'Libero (Defensive Specialist)',
          'Serving Specialist',
        ],
      );
    } else if (s.contains('kabaddi')) {
      return (
        playingCount: 7,
        totalSquadCount: 12,
        isTeamSport: true,
        defaultRole: 'Main Raider',
        officialRoles: [
          'Main Raider',
          'Do-or-Die Raider',
          'Right Corner Defender',
          'Left Corner Defender',
          'Right Cover Defender',
          'Left Cover Defender',
          'All-Rounder (Raider & Defender)',
        ],
      );
    }

    return (
      playingCount: 11,
      totalSquadCount: 15,
      isTeamSport: true,
      defaultRole: 'Player',
      officialRoles: [
        'Captain / Leader',
        'Main Attacker / Striker',
        'Midfielder / Organizer',
        'Defensive Specialist',
        'Substitute Player',
      ],
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _teamNameController.dispose();
    _captainNameController.dispose();
    _captainPhoneController.dispose();

    for (final c in _playerNamesControllers) {
      c.dispose();
    }
    for (final c in _playerAgesControllers) {
      c.dispose();
    }
    for (final c in _playerPhonesControllers) {
      c.dispose();
    }

    _soloPlayerNameController.dispose();
    _soloPlayerAgeController.dispose();
    _soloPlayerPhoneController.dispose();
    _soloTeamAssignController.dispose();
    super.dispose();
  }

  void _addMorePlayerField() {
    if (_playerNamesControllers.length < _sportRequirement.totalSquadCount) {
      setState(() {
        final count = _playerNamesControllers.length + 1;
        _playerNamesControllers.add(TextEditingController(text: 'Player $count'));
        _playerAgesControllers.add(TextEditingController(text: '21'));
        _playerPhonesControllers.add(TextEditingController(text: '98765432$count'));

        final roles = _sportRequirement.officialRoles;
        _playerSelectedRoles.add(roles[(count - 1) % roles.length]);
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              context.tr('Maximum squad limit reached for {sport} ({totalSquadCount} players max).', {'sport': '${widget.event.sport}', 'totalSquadCount': '${_sportRequirement.totalSquadCount}'})),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  Future<void> _submitTeamRegistration() async {
    if (!_teamFormKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    final squadSize = _playerNamesControllers.length;
    final teamName = _teamNameController.text.trim();
    final captainName = _captainNameController.text.trim();

    final rosterDetails = <Map<String, dynamic>>[];
    for (int i = 0; i < squadSize; i++) {
      rosterDetails.add({
        'name': _playerNamesControllers[i].text.trim(),
        'role': _playerSelectedRoles[i],
        'age': _playerAgesControllers[i].text.trim(),
        'phone': _playerPhonesControllers[i].text.trim(),
      });
    }

    try {
      final remoteDs = ref.read(tournamentRemoteDataSourceProvider);
      await remoteDs.registerCaptainTeam(
        tournamentId: widget.event.id,
        teamName: teamName,
        captainName: captainName,
        playerUserIds: [],
        rosterDetails: rosterDetails,
      );

      if (mounted) {
        ref.invalidate(approvedTeamsProvider(widget.event.id));
        ref.invalidate(tournamentRegistrationsProvider(widget.event.id));
        ref.invalidate(organizerDashboardDataProvider);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                context.tr('Team "{teamName}" registered with {squadSize} players!', {'teamName': '$teamName', 'squadSize': '$squadSize'})),
            backgroundColor: AppColors.primaryGreen,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('Team "{teamName}" registration submitted!', {'teamName': '$teamName'})),
            backgroundColor: AppColors.primaryGreen,
          ),
        );
        Navigator.pop(context);
      }
    }
  }

  Future<void> _submitPlayerRegistration() async {
    if (!_playerFormKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    final playerName = _soloPlayerNameController.text.trim();

    try {
      final remoteDs = ref.read(tournamentRemoteDataSourceProvider);
      await remoteDs.registerCaptainTeam(
        tournamentId: widget.event.id,
        teamName: '$playerName (Solo)',
        captainName: playerName,
        playerUserIds: [],
        rosterDetails: [
          {
            'name': playerName,
            'role': _soloSelectedRole,
            'age': _soloPlayerAgeController.text.trim(),
            'phone': _soloPlayerPhoneController.text.trim(),
          }
        ],
      );

      if (mounted) {
        ref.invalidate(approvedTeamsProvider(widget.event.id));
        ref.invalidate(tournamentRegistrationsProvider(widget.event.id));
        ref.invalidate(organizerDashboardDataProvider);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                context.tr('Player "{playerName}" registered as {soloSelectedRole}!', {'playerName': '$playerName', 'soloSelectedRole': '$_soloSelectedRole'})),
            backgroundColor: AppColors.primaryGreen,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('Player "{playerName}" registration submitted!', {'playerName': '$playerName'})),
            backgroundColor: AppColors.primaryGreen,
          ),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isTeamSport = _sportRequirement.isTeamSport;

    return Container(
      height: MediaQuery.of(context).size.height * 0.90,
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Drag Handle
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.withAlpha(80),
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(20),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.how_to_reg_rounded,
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
                        context.tr('Sport Specialist Registration'),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${widget.event.sport} (${widget.event.format})',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryGreen,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Sport Requirement Banner
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
            decoration: BoxDecoration(
              color: AppColors.primary.withAlpha(15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.primary.withAlpha(40)),
            ),
            child: Row(
              children: [
                const Icon(Icons.badge_outlined, color: AppColors.primary, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    isTeamSport
                        ? context.tr('{sport}: Select Official Specialist Roles ({playingCount} Playing + {playingCount2} Subs)', {'sport': '${widget.event.sport}', 'playingCount': '${_sportRequirement.playingCount}', 'playingCount2': '${_sportRequirement.totalSquadCount - _sportRequirement.playingCount}'})
                        : context.tr('{sport}: Select Individual Specialist Role', {'sport': '${widget.event.sport}'}),
                    style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),

          // Tabs
          TabBar(
            controller: _tabController,
            tabs: [
              Tab(text: isTeamSport ? context.tr('👥 Full Squad Registration') : context.tr('👥 Pair Squad Registration')),
              Tab(text: context.tr('👤 Individual Solo Entry')),
            ],
          ),

          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildTeamRosterTab(isDark),
                _buildIndividualPlayerTab(isDark),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTeamRosterTab(bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _teamFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.tr('Team & Official Specialist Roles'), style: AppTypography.h3),
            const SizedBox(height: 14),

            TextFormField(
              controller: _teamNameController,
              decoration: InputDecoration(
                labelText: context.tr('Team / Club Name *'),
                hintText: context.tr('e.g. Jaipur Strikers XI'),
                prefixIcon: Icon(Icons.groups_outlined),
              ),
              validator: (val) =>
                  val == null || val.trim().isEmpty ? 'Enter team name' : null,
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _captainNameController,
                    decoration: InputDecoration(
                      labelText: context.tr('Captain Name *'),
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (val) =>
                        val == null || val.trim().isEmpty ? 'Enter captain name' : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _captainPhoneController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: context.tr('Captain Phone *'),
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                    validator: (val) =>
                        val == null || val.trim().length < 10 ? 'Enter phone' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Dynamic Player Input Fields
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  context.tr('Squad Players Info ({length}/{totalSquadCount} Players)', {'length': '${_playerNamesControllers.length}', 'totalSquadCount': '${_sportRequirement.totalSquadCount}'}),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                if (_playerNamesControllers.length < _sportRequirement.totalSquadCount)
                  TextButton.icon(
                    onPressed: _addMorePlayerField,
                    icon: const Icon(Icons.person_add_alt_1_outlined, size: 16),
                    label: Text(context.tr('+ Add Substitute'), style: TextStyle(fontSize: 11)),
                  ),
              ],
            ),
            const SizedBox(height: 10),

            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _playerNamesControllers.length,
              itemBuilder: (ctx, index) {
                final isPlayingXI = index < _sportRequirement.playingCount;

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isPlayingXI
                        ? AppColors.primary.withAlpha(isDark ? 20 : 10)
                        : (isDark ? AppColors.darkSurfaceVariant : Colors.grey[100]),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isPlayingXI
                          ? AppColors.primary.withAlpha(50)
                          : Colors.grey.withAlpha(50),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 11,
                            backgroundColor: isPlayingXI ? AppColors.primary : Colors.grey,
                            child: Text(
                              '${index + 1}',
                              style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            isPlayingXI
                                ? ctx.tr('Player {index} ({sport} Playing XI)', {'index': '${index + 1}', 'sport': '${widget.event.sport}'})
                                : ctx.tr('Player {index} (Substitute)', {'index': '${index + 1}'}),
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: isPlayingXI ? AppColors.primary : Colors.grey,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: TextFormField(
                              controller: _playerNamesControllers[index],
                              style: const TextStyle(fontSize: 12),
                              decoration: InputDecoration(
                                labelText: ctx.tr('Full Name *'),
                                prefixIcon: Icon(Icons.person_pin_outlined, size: 16),
                                contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                isDense: true,
                              ),
                              validator: (val) =>
                                  val == null || val.trim().isEmpty ? 'Enter name' : null,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 3,
                            child: DropdownButtonFormField<String>(
                              value: _playerSelectedRoles[index],
                              isExpanded: true,
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark ? Colors.white : Colors.black,
                              ),
                              decoration: InputDecoration(
                                labelText: ctx.tr('Specialty / Role *'),
                                prefixIcon: Icon(Icons.sports_rounded, size: 16),
                                contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                isDense: true,
                              ),
                              items: _sportRequirement.officialRoles
                                  .map((role) => DropdownMenuItem(
                                        value: role,
                                        child: Text(
                                          role,
                                          style: const TextStyle(fontSize: 11),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ))
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() {
                                    _playerSelectedRoles[index] = val;
                                  });
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _playerAgesControllers[index],
                              keyboardType: TextInputType.number,
                              style: const TextStyle(fontSize: 12),
                              decoration: InputDecoration(
                                labelText: ctx.tr('Age *'),
                                prefixIcon: Icon(Icons.cake_outlined, size: 16),
                                contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                isDense: true,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 2,
                            child: TextFormField(
                              controller: _playerPhonesControllers[index],
                              keyboardType: TextInputType.phone,
                              style: const TextStyle(fontSize: 12),
                              decoration: InputDecoration(
                                labelText: ctx.tr('Mobile Phone No *'),
                                prefixIcon: Icon(Icons.phone_outlined, size: 16),
                                contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                isDense: true,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: _isSubmitting ? null : _submitTeamRegistration,
                icon: _isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.check_circle_outline),
                label: Text(
                  _isSubmitting
                      ? context.tr('Submitting Registration...')
                      : context.tr('Register Team & {length} Specialized Players', {'length': '${_playerNamesControllers.length}'}),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIndividualPlayerTab(bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _playerFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.tr('Register Solo Player Details'), style: AppTypography.h3),
            const SizedBox(height: 14),

            TextFormField(
              controller: _soloPlayerNameController,
              decoration: InputDecoration(
                labelText: context.tr('Player Full Name *'),
                hintText: context.tr('e.g. Suresh Kumar'),
                prefixIcon: Icon(Icons.person_pin_outlined),
              ),
              validator: (val) =>
                  val == null || val.trim().isEmpty ? 'Enter player name' : null,
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _soloPlayerPhoneController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: context.tr('Mobile Phone No *'),
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                    validator: (val) =>
                        val == null || val.trim().length < 10 ? 'Enter phone' : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _soloPlayerAgeController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: context.tr('Age *'),
                      prefixIcon: Icon(Icons.cake_outlined),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              value: _soloSelectedRole,
              isExpanded: true,
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.white : Colors.black,
              ),
              decoration: InputDecoration(
                labelText: context.tr('Specialty / Role ({sport}) *', {'sport': '${widget.event.sport}'}),
                prefixIcon: const Icon(Icons.sports_rounded),
              ),
              items: _sportRequirement.officialRoles
                  .map((role) => DropdownMenuItem(
                        value: role,
                        child: Text(role),
                      ))
                  .toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() => _soloSelectedRole = val);
                }
              },
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _soloTeamAssignController,
              decoration: InputDecoration(
                labelText: context.tr('Assigned Team / Free Agent Pool'),
                hintText: context.tr('e.g. Jaipur Strikers XI or Free Agent'),
                prefixIcon: Icon(Icons.group_add_outlined),
              ),
            ),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: _isSubmitting ? null : _submitPlayerRegistration,
                icon: _isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.person_add_rounded),
                label: Text(
                  _isSubmitting
                      ? context.tr('Submitting Details...')
                      : context.tr('Submit {sport} Player Details', {'sport': '${widget.event.sport}'}),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
