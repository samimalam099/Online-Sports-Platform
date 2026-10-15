import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/providers/core_providers.dart';
import '../providers/organizer_auth_providers.dart';
import '../providers/organizer_dashboard_provider.dart';
import '../../domain/entities/organizer_dashboard_data.dart';
import '../../../tournaments/presentation/providers/tournament_providers.dart';
import '../../../payments/presentation/providers/payment_providers.dart';
import '../widgets/activity_list.dart';
import '../widgets/dashboard_skeleton_loader.dart';
import '../widgets/event_card.dart';
import '../widgets/event_details_modal.dart';
import '../widgets/match_card.dart';
import '../widgets/organizer_header.dart';
import '../widgets/organizer_sidebar.dart';
import '../widgets/pending_action_card.dart';
import '../widgets/stat_card.dart';
import '../widgets/stat_detail_modal.dart';
import '../widgets/registration_details_modal.dart';
import '../widgets/tournament_management_panel.dart';
import '../../../partner_dashboards/presentation/pages/ground_and_academies_dashboard_page.dart';

class OrganizerDashboardPage extends ConsumerStatefulWidget {
  final String activeTab;

  const OrganizerDashboardPage({
    super.key,
    this.activeTab = 'dashboard',
  });

  @override
  ConsumerState<OrganizerDashboardPage> createState() =>
      _OrganizerDashboardPageState();
}

class _OrganizerDashboardPageState
    extends ConsumerState<OrganizerDashboardPage> {
  late String _currentTab;
  String _searchQuery = '';
  DateTime? _lastBackPressTime;

  // Settings Form Controllers & State
  final _orgNameCtrl = TextEditingController();
  final _orgBioCtrl = TextEditingController();
  final _orgCityCtrl = TextEditingController();
  final _orgStateCtrl = TextEditingController();
  final _orgMobileCtrl = TextEditingController();
  bool _isSavingSettings = false;
  bool _isSettingsInitialized = false;

  // Interactive Tab Data
  final List<Map<String, dynamic>> _teamsList = [];
  final List<Map<String, dynamic>> _playersList = [];
  final List<Map<String, dynamic>> _rulesConfig = [];

  @override
  void initState() {
    super.initState();
    _currentTab = widget.activeTab;
  }

  @override
  void dispose() {
    _orgNameCtrl.dispose();
    _orgBioCtrl.dispose();
    _orgCityCtrl.dispose();
    _orgStateCtrl.dispose();
    _orgMobileCtrl.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant OrganizerDashboardPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.activeTab != widget.activeTab) {
      setState(() {
        _currentTab = widget.activeTab;
      });
    }
  }

  void _onSelectTab(String tabKey) {
    if (tabKey == 'create_event') {
      context.push(AppRoutes.organizerEventsCreate);
      return;
    }
    if (tabKey == 'wallet') {
      context.push(AppRoutes.wallet);
      return;
    }
    if (tabKey == 'notifications') {
      context.push(AppRoutes.notifications);
      return;
    }
    if (tabKey == 'logout') {
      _handleLogout();
      return;
    }

    setState(() {
      _currentTab = tabKey;
    });

    switch (tabKey) {
      case 'dashboard':
        context.go(AppRoutes.organizerDashboard);
        break;
      case 'grounds_academies':
        context.go(AppRoutes.organizerGroundsAcademies);
        break;
      case 'events':
        context.go(AppRoutes.organizerEvents);
        break;
      case 'teams':
        context.go(AppRoutes.organizerTeams);
        break;
      case 'registrations':
        context.push(AppRoutes.organizerRegistrations);
        break;
      case 'players':
        context.go(AppRoutes.organizerPlayers);
        break;
      case 'matches':
      case 'fixtures':
      case 'results':
        context.go(AppRoutes.organizerMatches);
        break;
      case 'rules':
        context.go(AppRoutes.organizerRules);
        break;
      case 'settings':
      case 'profile':
        context.go(AppRoutes.organizerSettings);
        break;
    }
  }

  Future<void> _handleLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Logout'),
        content: const Text(
            'Are you sure you want to log out of PlayXera Organizer Hub?'),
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
      await ref.read(organizerAuthStateProvider.notifier).logout();
      if (mounted) {
        context.go(AppRoutes.login);
      }
    }
  }

  Future<void> _handleUpdateRegistration(
      String tournamentId, String registrationId, String status) async {
    try {
      final remoteDs = ref.read(tournamentRemoteDataSourceProvider);
      String targetTournamentId = tournamentId;
      if (targetTournamentId.isEmpty) {
        final dashboardData = ref.read(organizerDashboardDataProvider).asData?.value;
        if (dashboardData != null && dashboardData.upcomingEvents.isNotEmpty) {
          targetTournamentId = dashboardData.upcomingEvents.first.id;
        }
      }

      await remoteDs.updateRegistrationStatus(
        tournamentId: targetTournamentId,
        registrationId: registrationId,
        status: status,
      );
      ref.invalidate(organizerDashboardDataProvider);
      if (targetTournamentId.isNotEmpty) {
        ref.invalidate(approvedTeamsProvider(targetTournamentId));
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Registration ${status.toLowerCase()} successfully!'),
          backgroundColor:
              status == 'APPROVED' ? AppColors.primaryGreen : Colors.red,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update registration: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showGenerateFixturesDialog(BuildContext context, [String? preselectedId]) {
    final dashboardAsync = ref.read(organizerDashboardDataProvider);
    final events = dashboardAsync.asData?.value.upcomingEvents ?? [];

    if (events.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No active tournaments found to generate fixtures.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    String selectedTournamentId = preselectedId ?? events.first.id;
    bool isGenerating = false;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Row(
                children: [
                  Icon(Icons.auto_awesome_rounded, color: AppColors.primary),
                  SizedBox(width: 8),
                  Text('Generate Fixtures & Draws'),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Select a tournament to auto-generate match fixtures based on approved registered teams.',
                    style: TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: selectedTournamentId,
                    decoration: const InputDecoration(
                      labelText: 'Select Tournament',
                      border: OutlineInputBorder(),
                    ),
                    items: events.map((e) {
                      return DropdownMenuItem<String>(
                        value: e.id,
                        child: Text('${e.title} (${e.sport})'),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setDialogState(() => selectedTournamentId = val);
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: isGenerating ? null : () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryGreen,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: isGenerating
                      ? null
                      : () async {
                          setDialogState(() => isGenerating = true);
                          try {
                            final remoteDs =
                                ref.read(tournamentRemoteDataSourceProvider);
                            final res = await remoteDs
                                .generateFixtures(selectedTournamentId);
                            ref.invalidate(organizerDashboardDataProvider);
                            ref.invalidate(
                                tournamentFixturesProvider(selectedTournamentId));
                            if (!mounted) return;
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                    res['message']?.toString() ??
                                        'Fixtures generated successfully!'),
                                backgroundColor: AppColors.primaryGreen,
                              ),
                            );
                            _onSelectTab('matches');
                          } catch (e) {
                            setDialogState(() => isGenerating = false);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Failed to generate fixtures: $e'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                  icon: isGenerating
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.bolt_rounded, size: 18),
                  label: Text(isGenerating ? 'Generating...' : 'Generate Fixtures'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showFixtureOptionsDialog(BuildContext context, [String? preselectedId]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.withAlpha(100),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Match Fixtures & Scheduling',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Choose how you want to schedule match fixtures for your tournament.',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 20),

                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: AppColors.primaryGreen.withAlpha(80)),
                  ),
                  tileColor: AppColors.primaryGreen.withAlpha(15),
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.primaryGreen,
                    child: Icon(Icons.bolt_rounded, color: Colors.white),
                  ),
                  title: const Text('Auto-Generate Draws & Fixtures', style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: const Text('Automatically pair approved teams into tournament draws'),
                  onTap: () {
                    Navigator.pop(ctx);
                    _showGenerateFixturesDialog(context, preselectedId);
                  },
                ),
                const SizedBox(height: 12),

                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: AppColors.primary.withAlpha(80)),
                  ),
                  tileColor: AppColors.primary.withAlpha(15),
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.primary,
                    child: Icon(Icons.edit_calendar_rounded, color: Colors.white),
                  ),
                  title: const Text('Add Custom Match Fixture (Manual)', style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: const Text('Manually select registered teams, date, venue & round/group'),
                  onTap: () {
                    Navigator.pop(ctx);
                    _showCreateCustomFixtureModal(context, preselectedId);
                  },
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showCreateCustomFixtureModal(BuildContext context, [String? preselectedId]) {
    final dashboardAsync = ref.read(organizerDashboardDataProvider);
    final events = dashboardAsync.asData?.value.upcomingEvents ?? [];

    if (events.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No active tournaments found.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    String selectedTournamentId = preselectedId ?? events.first.id;
    final teamACtrl = TextEditingController();
    final teamBCtrl = TextEditingController();
    final venueCtrl = TextEditingController(text: events.first.venue);
    final roundCtrl = TextEditingController(text: 'Group Stage - Match 1');
    DateTime selectedDateTime = DateTime.now().add(const Duration(days: 1, hours: 4));
    bool isSaving = false;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final approvedTeamsAsync = ref.watch(approvedTeamsProvider(selectedTournamentId));
            final registeredTeamNames = approvedTeamsAsync.asData?.value
                    .map((t) => (t['team']?['name'] ?? t['teamName'] ?? t['name'] ?? '').toString())
                    .where((n) => n.isNotEmpty)
                    .toList() ??
                [];

            return AlertDialog(
              title: const Row(
                children: [
                  Icon(Icons.sports_soccer_rounded, color: AppColors.primary),
                  SizedBox(width: 8),
                  Text('Create Custom Match Fixture'),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DropdownButtonFormField<String>(
                      value: selectedTournamentId,
                      decoration: const InputDecoration(
                        labelText: 'Select Tournament *',
                        border: OutlineInputBorder(),
                      ),
                      items: events.map((e) {
                        return DropdownMenuItem<String>(
                          value: e.id,
                          child: Text('${e.title} (${e.sport})'),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() {
                            selectedTournamentId = val;
                            final selectedEvt = events.firstWhere((e) => e.id == val);
                            if (venueCtrl.text.isEmpty) {
                              venueCtrl.text = selectedEvt.venue;
                            }
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),

                    // Team A Selector
                    if (registeredTeamNames.isNotEmpty) ...[
                      DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
                          labelText: 'Select Home Team (Team A) *',
                          prefixIcon: Icon(Icons.shield_outlined),
                          border: OutlineInputBorder(),
                        ),
                        items: registeredTeamNames.map((name) {
                          return DropdownMenuItem<String>(
                            value: name,
                            child: Text(name),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setDialogState(() {
                              teamACtrl.text = val;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 8),
                    ],
                    TextField(
                      controller: teamACtrl,
                      decoration: const InputDecoration(
                        labelText: 'Home Team Name (Team A) *',
                        hintText: 'Or type custom team name...',
                        prefixIcon: Icon(Icons.edit_note_rounded),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Team B Selector
                    if (registeredTeamNames.isNotEmpty) ...[
                      DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
                          labelText: 'Select Away Team (Team B) *',
                          prefixIcon: Icon(Icons.shield_outlined),
                          border: OutlineInputBorder(),
                        ),
                        items: registeredTeamNames.map((name) {
                          return DropdownMenuItem<String>(
                            value: name,
                            child: Text(name),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setDialogState(() {
                              teamBCtrl.text = val;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 8),
                    ],
                    TextField(
                      controller: teamBCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Away Team Name (Team B) *',
                        hintText: 'Or type custom team name...',
                        prefixIcon: Icon(Icons.edit_note_rounded),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),

                    TextField(
                      controller: roundCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Round / Group (e.g. Semi-Final, Match 1)',
                        prefixIcon: Icon(Icons.emoji_events_outlined),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: venueCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Venue / Stadium',
                        prefixIcon: Icon(Icons.place_outlined),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () async {
                        final pickedDate = await showDatePicker(
                          context: context,
                          initialDate: selectedDateTime,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (pickedDate != null) {
                          final pickedTime = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay.fromDateTime(selectedDateTime),
                          );
                          if (pickedTime != null) {
                            setDialogState(() {
                              selectedDateTime = DateTime(
                                pickedDate.year,
                                pickedDate.month,
                                pickedDate.day,
                                pickedTime.hour,
                                pickedTime.minute,
                              );
                            });
                          }
                        }
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Match Date & Time *',
                          prefixIcon: Icon(Icons.calendar_today_rounded),
                          border: OutlineInputBorder(),
                        ),
                        child: Text(
                          '${selectedDateTime.day}/${selectedDateTime.month}/${selectedDateTime.year} ${TimeOfDay.fromDateTime(selectedDateTime).format(context)}',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving ? null : () => Navigator.pop(ctx),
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
                          if (teamACtrl.text.trim().isEmpty || teamBCtrl.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Please enter both Team A and Team B names.'),
                                backgroundColor: Colors.orange,
                              ),
                            );
                            return;
                          }
                          setDialogState(() => isSaving = true);
                          try {
                            final remoteDs = ref.read(tournamentRemoteDataSourceProvider);
                            await remoteDs.createCustomFixture(
                              tournamentId: selectedTournamentId,
                              teamAName: teamACtrl.text.trim(),
                              teamBName: teamBCtrl.text.trim(),
                              scheduledAt: selectedDateTime.toIso8601String(),
                              venue: venueCtrl.text.trim().isNotEmpty ? venueCtrl.text.trim() : null,
                              roundOrGroup: roundCtrl.text.trim().isNotEmpty ? roundCtrl.text.trim() : null,
                            );
                            ref.invalidate(organizerDashboardDataProvider);
                            ref.invalidate(tournamentFixturesProvider(selectedTournamentId));
                            if (!mounted) return;
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Custom match fixture created successfully!'),
                                backgroundColor: AppColors.primaryGreen,
                              ),
                            );
                            _onSelectTab('matches');
                          } catch (e) {
                            setDialogState(() => isSaving = false);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Failed to create custom fixture: $e'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                  icon: isSaving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.add_rounded, size: 18),
                  label: Text(isSaving ? 'Creating...' : 'Create Fixture'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  String _getPageTitle() {
    switch (_currentTab) {
      case 'grounds_academies':
        return 'Ground & Academies Hub';
      case 'events':
        return 'My Events & Tournaments';
      case 'teams':
        return 'Registered Teams Roster';
      case 'players':
        return 'Registered Players Directory';
      case 'matches':
      case 'fixtures':
      case 'results':
        return 'Matches, Fixtures & Results';
      case 'rules':
        return 'Rules & Regulations';
      case 'settings':
      case 'profile':
        return 'Organization Settings';
      case 'dashboard':
      default:
        return 'Organizer Dashboard';
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(organizerAuthStateProvider);
    final organizer = authState.organizer;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isDesktop = MediaQuery.of(context).size.width >= 960;
    final dashboardAsync = ref.watch(organizerDashboardDataProvider);

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return;

        // If on a sub-tab, system back returns to main dashboard tab
        if (_currentTab != 'dashboard') {
          setState(() {
            _currentTab = 'dashboard';
          });
          context.go(AppRoutes.organizerDashboard);
          return;
        }

        // On main dashboard tab, prompt double-tap to exit app cleanly without leaking to Player App
        final now = DateTime.now();
        if (_lastBackPressTime == null ||
            now.difference(_lastBackPressTime!) > const Duration(seconds: 2)) {
          _lastBackPressTime = now;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Press back again to exit Playxera Organizer Hub'),
              duration: Duration(seconds: 2),
            ),
          );
          return;
        }

        SystemNavigator.pop();
      },
      child: Scaffold(
        drawer: isDesktop
            ? null
            : Drawer(
                child: OrganizerSidebar(
                  activeTab: _currentTab,
                  onSelectTab: (key) {
                    Navigator.pop(context);
                    _onSelectTab(key);
                  },
                  onLogout: () {
                    Navigator.pop(context);
                    _handleLogout();
                  },
                ),
              ),
        body: Row(
          children: [
            // Desktop Left Sidebar
            if (isDesktop)
              OrganizerSidebar(
                activeTab: _currentTab,
                onSelectTab: _onSelectTab,
                onLogout: _handleLogout,
              ),

            // Main View Layout
            Expanded(
              child: Column(
                children: [
                  // Top Header Bar
                  OrganizerHeader(
                    title: _getPageTitle(),
                    organizer: organizer,
                    notifications: dashboardAsync.asData?.value.notifications ?? [],
                    isSubTab: _currentTab != 'dashboard',
                    onBackPressed: () {
                      if (_currentTab != 'dashboard') {
                        setState(() {
                          _currentTab = 'dashboard';
                        });
                        context.go(AppRoutes.organizerDashboard);
                      }
                    },
                    onSearchChanged: (val) {
                      setState(() {
                        _searchQuery = val;
                      });
                    },
                    onSelectMenuOption: (opt) {
                      if (opt == 'logout') {
                        _handleLogout();
                      } else if (opt == 'profile' || opt == 'settings') {
                        _onSelectTab('settings');
                      }
                    },
                    onClearNotifications: () {},
                  ),
                  const Divider(height: 1),

                  // Main Content View Body
                  Expanded(
                    child: dashboardAsync.when(
                      loading: () => const DashboardSkeletonLoader(),
                      error: (err, stack) => Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.error_outline_rounded,
                                  size: 48, color: Colors.red),
                              const SizedBox(height: 12),
                              Text('Failed to load dashboard data: $err'),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: () => ref.refresh(
                                    organizerDashboardDataProvider),
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        ),
                      ),
                      data: (data) => _buildTabContent(context, data, isDark),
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

  Widget _buildTabContent(
    BuildContext context,
    dynamic data,
    bool isDark,
  ) {
    switch (_currentTab) {
      case 'grounds_academies':
        return const GroundAndAcademiesDashboardPage();
      case 'events':
        return _buildEventsView(context, data, isDark);
      case 'teams':
        return _buildTeamsView(context, data, isDark);
      case 'players':
        return _buildPlayersView(context, data, isDark);
      case 'matches':
      case 'fixtures':
      case 'results':
        return _buildMatchesView(context, data, isDark);
      case 'rules':
        return _buildRulesView(context, isDark);
      case 'settings':
      case 'profile':
        return _buildSettingsView(context, isDark);
      case 'dashboard':
      default:
        return _buildOverviewDashboard(context, data, isDark);
    }
  }

  Widget _buildOverviewDashboard(
    BuildContext context,
    dynamic data,
    bool isDark,
  ) {
    final screenWidth = MediaQuery.of(context).size.width;
    final statCrossAxisCount = screenWidth > 1200
        ? 4
        : screenWidth > 768
            ? 3
            : 2;

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(organizerDashboardDataProvider);
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner Welcome Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0E395B), Color(0xFF1A5F7A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withAlpha(40),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Welcome Back, Organizer! 🏆',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Manage your tournaments, approve teams, schedule fixtures, and publish live results.',
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 12,
                          runSpacing: 10,
                          children: [
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryGreen,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 18, vertical: 12),
                              ),
                              onPressed: () =>
                                  context.push(AppRoutes.organizerEventsCreate),
                              icon: const Icon(Icons.add_circle_outline_rounded,
                                  size: 18),
                              label: const Text(
                                'Create New Event',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 0. Playxera Wallet & Revenue Overview (Connected to Backend)
            Consumer(
              builder: (context, ref, _) {
                final walletAsync = ref.watch(userWalletProvider);
                final balance = walletAsync.asData?.value.balance ?? 0.0;
                final balanceStr = '₹${balance % 1 == 0 ? balance.toInt().toString() : balance.toStringAsFixed(2)}';

                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(10),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.primaryGreen.withAlpha(25),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.account_balance_wallet_rounded,
                          color: AppColors.primaryGreen,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Organizer Wallet Balance',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.black54,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              balanceStr,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0E395B),
                              ),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: () => context.push(AppRoutes.wallet),
                        icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                        label: const Text('Manage Wallet'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryGreen,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 20),

            // 1. Statistics Cards (7 KPI Cards)
            Text('Tournament Statistics', style: AppTypography.h3),
            const SizedBox(height: 12),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: statCrossAxisCount,
              childAspectRatio: screenWidth < 600 ? 1.55 : 1.35,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
                StatCard(
                  title: 'Total Events',
                  value: '${data.totalEvents}',
                  description: 'Hosted Season 2026',
                  icon: Icons.emoji_events_rounded,
                  color: const Color(0xFF0E395B),
                  onViewDetails: () => StatDetailModal.show(context, type: StatType.totalEvents, data: data),
                ),
                StatCard(
                  title: 'Active Events',
                  value: '${data.activeEvents}',
                  description: 'Currently Running',
                  icon: Icons.bolt_rounded,
                  color: AppColors.primaryGreen,
                  onViewDetails: () => StatDetailModal.show(context, type: StatType.activeEvents, data: data),
                ),
                StatCard(
                  title: 'Upcoming Matches',
                  value: '${data.upcomingMatchesCount}',
                  description: 'Scheduled Fixtures',
                  icon: Icons.calendar_month_rounded,
                  color: Colors.orange,
                  onViewDetails: () => StatDetailModal.show(context, type: StatType.upcomingMatches, data: data),
                ),
                StatCard(
                  title: 'Registered Teams',
                  value: '${data.registeredTeamsCount}',
                  description: 'Verified Squads',
                  icon: Icons.groups_rounded,
                  color: Colors.purple,
                  onViewDetails: () => StatDetailModal.show(context, type: StatType.registeredTeams, data: data),
                ),
                StatCard(
                  title: 'Registered Players',
                  value: '${data.registeredPlayersCount}',
                  description: 'Active Rosters',
                  icon: Icons.person_rounded,
                  color: Colors.teal,
                  onViewDetails: () => StatDetailModal.show(context, type: StatType.registeredPlayers, data: data),
                ),
                StatCard(
                  title: 'Completed Matches',
                  value: '${data.completedMatchesCount}',
                  description: 'Results Validated',
                  icon: Icons.check_circle_rounded,
                  color: Colors.blue,
                  onViewDetails: () => StatDetailModal.show(context, type: StatType.completedMatches, data: data),
                ),
                StatCard(
                  title: 'Pending Approvals',
                  value: '${data.pendingApprovalsCount}',
                  description: 'Awaiting Verification',
                  icon: Icons.pending_actions_rounded,
                  color: Colors.deepOrange,
                  onViewDetails: () => StatDetailModal.show(context, type: StatType.pendingApprovals, data: data),
                ),
              ],
            ),
            const SizedBox(height: 28),

            // 2. Tournament Self-Service Management Panel (Matching Admin Panel Layout)
            TournamentManagementPanel(events: data.upcomingEvents),
            const SizedBox(height: 28),

            // 3. Main Split View: Upcoming Events & Pending Actions
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Upcoming Events Column
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Upcoming Events', style: AppTypography.h3),
                          TextButton(
                            onPressed: () => _onSelectTab('events'),
                            child: const Text('View All Events'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ...data.upcomingEvents.map((evt) {
                        return EventCard(
                          event: evt,
                          onView: () => EventDetailsModal.show(context, evt),
                          onManage: () => EventDetailsModal.show(context, evt),
                        );
                      }).toList(),

                      const SizedBox(height: 20),
                      // Upcoming Matches Section
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Upcoming Matches', style: AppTypography.h3),
                          TextButton(
                            onPressed: () => _onSelectTab('matches'),
                            child: const Text('View All Matches'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ...data.upcomingMatches.map((m) {
                        return MatchCard(
                          match: m,
                          onViewMatch: () => context.push(AppRoutes.liveScoring.replaceAll(':id', m.id)),
                        );
                      }).toList(),
                    ],
                  ),
                ),

                if (screenWidth > 900) ...[
                  const SizedBox(width: 20),
                  // Sidebar Column: Pending Actions & Activity Stream
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Pending Actions', style: AppTypography.h3),
                        const SizedBox(height: 12),
                        ...data.pendingActions.map((pa) {
                          return PendingActionCard(
                            title: pa.title,
                            subtitle: pa.subtitle,
                            category: pa.category,
                            actionLabel: pa.actionLabel,
                            isApproved: pa.isApproved,
                            onViewDetails: () {
                              RegistrationDetailsModal.show(
                                context,
                                item: pa,
                                onApprove: () {
                                  if (pa.tournamentId != null &&
                                      pa.tournamentId!.isNotEmpty) {
                                    _handleUpdateRegistration(
                                        pa.tournamentId!, pa.id, 'APPROVED');
                                  }
                                },
                                onReject: () {
                                  if (pa.tournamentId != null &&
                                      pa.tournamentId!.isNotEmpty) {
                                    _handleUpdateRegistration(
                                        pa.tournamentId!, pa.id, 'REJECTED');
                                  }
                                },
                              );
                            },
                            onAction: () {
                              if (pa.tournamentId != null &&
                                  pa.tournamentId!.isNotEmpty) {
                                _handleUpdateRegistration(
                                    pa.tournamentId!, pa.id, 'APPROVED');
                              } else {
                                _onSelectTab('teams');
                              }
                            },
                            onReject: () {
                              if (pa.tournamentId != null &&
                                  pa.tournamentId!.isNotEmpty) {
                                _handleUpdateRegistration(
                                    pa.tournamentId!, pa.id, 'REJECTED');
                              }
                            },
                          );
                        }).toList(),

                        const SizedBox(height: 20),
                        ActivityList(activities: data.recentActivities),
                      ],
                    ),
                  ),
                ],
              ],
            ),

            // Mobile/Tablet Layout for Pending Actions & Activities
            if (screenWidth <= 900) ...[
              const SizedBox(height: 24),
              Text('Pending Actions', style: AppTypography.h3),
              const SizedBox(height: 12),
              ...data.pendingActions.map((pa) {
                return PendingActionCard(
                  title: pa.title,
                  subtitle: pa.subtitle,
                  category: pa.category,
                  actionLabel: pa.actionLabel,
                  isApproved: pa.isApproved,
                  onViewDetails: () {
                    RegistrationDetailsModal.show(
                      context,
                      item: pa,
                      onApprove: () {
                        if (pa.tournamentId != null &&
                            pa.tournamentId!.isNotEmpty) {
                          _handleUpdateRegistration(
                              pa.tournamentId!, pa.id, 'APPROVED');
                        }
                      },
                      onReject: () {
                        if (pa.tournamentId != null &&
                            pa.tournamentId!.isNotEmpty) {
                          _handleUpdateRegistration(
                              pa.tournamentId!, pa.id, 'REJECTED');
                        }
                      },
                    );
                  },
                  onAction: () {
                    if (pa.tournamentId != null && pa.tournamentId!.isNotEmpty) {
                      _handleUpdateRegistration(
                          pa.tournamentId!, pa.id, 'APPROVED');
                    } else {
                      _onSelectTab('teams');
                    }
                  },
                  onReject: () {
                    if (pa.tournamentId != null && pa.tournamentId!.isNotEmpty) {
                      _handleUpdateRegistration(
                          pa.tournamentId!, pa.id, 'REJECTED');
                    }
                  },
                );
              }).toList(),
              const SizedBox(height: 24),
              ActivityList(activities: data.recentActivities),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEventsView(BuildContext context, dynamic data, bool isDark) {
    final eventsList = (data.upcomingEvents as List? ?? []).where((e) {
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return e.title.toString().toLowerCase().contains(q) ||
          e.sport.toString().toLowerCase().contains(q) ||
          e.venue.toString().toLowerCase().contains(q);
    }).toList();

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text('My Events & Tournaments', style: AppTypography.h2),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                onPressed: () => context.push(AppRoutes.organizerEventsCreate),
                icon: const Icon(Icons.add_rounded, color: Colors.white),
                label: const Text('Create Event', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: eventsList.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.emoji_events_outlined, size: 64, color: Colors.grey),
                        const SizedBox(height: 12),
                        const Text('No events found', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        const Text('Create your first tournament event to receive team registrations.'),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () => context.push(AppRoutes.organizerEventsCreate),
                          icon: const Icon(Icons.add_circle_outline_rounded),
                          label: const Text('Create New Event'),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: eventsList.length,
                    itemBuilder: (ctx, index) {
                      final evt = eventsList[index];
                      return EventCard(
                        event: evt,
                        onView: () => EventDetailsModal.show(context, evt),
                        onManage: () => EventDetailsModal.show(context, evt),
                        onDelete: () => _confirmDeleteEvent(context, evt),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteEvent(BuildContext context, OrganizerEventItem event) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red),
            SizedBox(width: 8),
            Text('Delete Event'),
          ],
        ),
        content: Text('Are you sure you want to delete "${event.title}"? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                final remoteDs = ref.read(tournamentRemoteDataSourceProvider);
                await remoteDs.deleteTournament(event.id);
                ref.invalidate(organizerDashboardDataProvider);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Event "${event.title}" deleted successfully!'),
                    backgroundColor: Colors.red,
                  ),
                );
              } catch (e) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Failed to delete event: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Widget _buildTeamsView(BuildContext context, dynamic data, bool isDark) {
    final pendingActions = (data.pendingActions as List<PendingActionItem>? ?? []);

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text('Registered Teams & Approvals', style: AppTypography.h2),
              ),
              ElevatedButton.icon(
                onPressed: () => _showAddTeamDialog(context),
                icon: const Icon(Icons.group_add_rounded),
                label: const Text('Add Team'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: pendingActions.isEmpty && _teamsList.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.groups_outlined, size: 64, color: Colors.grey),
                        const SizedBox(height: 12),
                        const Text(
                          'No registered teams yet',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Teams that register for your events will appear here for verification and approval.',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                : ListView(
                    children: [
                      ...pendingActions.map((pa) {
                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            leading: const CircleAvatar(
                              backgroundColor: Colors.purple,
                              child: Icon(Icons.groups_rounded, color: Colors.white, size: 20),
                            ),
                            title: Text(pa.teamName ?? pa.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('${pa.tournamentName ?? "Tournament"} • Captain: ${pa.captainName ?? "Specified"}'),
                            trailing: pa.isApproved
                                ? const Chip(
                                    label: Text('Approved', style: TextStyle(color: Colors.white, fontSize: 11)),
                                    backgroundColor: AppColors.primaryGreen,
                                  )
                                : ElevatedButton(
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.deepOrange),
                                    onPressed: () {
                                      if (pa.tournamentId != null && pa.tournamentId!.isNotEmpty) {
                                        _handleUpdateRegistration(pa.tournamentId!, pa.id, 'APPROVED');
                                      }
                                    },
                                    child: const Text('Approve Team', style: TextStyle(color: Colors.white)),
                                  ),
                            onTap: () {
                              RegistrationDetailsModal.show(
                                context,
                                item: pa,
                                onApprove: () => _handleUpdateRegistration(pa.tournamentId ?? '', pa.id, 'APPROVED'),
                                onReject: () => _handleUpdateRegistration(pa.tournamentId ?? '', pa.id, 'REJECTED'),
                              );
                            },
                          ),
                        );
                      }),
                      ..._teamsList.map((t) {
                        final isApproved = t['isApproved'] as bool? ?? false;
                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            leading: const CircleAvatar(
                              backgroundColor: Colors.purple,
                              child: Icon(Icons.groups_rounded, color: Colors.white, size: 20),
                            ),
                            title: Text(t['name'] as String, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text(t['details'] as String),
                            trailing: isApproved
                                ? const Chip(
                                    label: Text('Approved', style: TextStyle(color: Colors.white, fontSize: 11)),
                                    backgroundColor: AppColors.primaryGreen,
                                  )
                                : ElevatedButton(
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.deepOrange),
                                    onPressed: () {
                                      setState(() {
                                        t['isApproved'] = true;
                                      });
                                    },
                                    child: const Text('Approve Team', style: TextStyle(color: Colors.white)),
                                  ),
                          ),
                        );
                      }),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  void _showAddTeamDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final captainCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Register New Team'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Team Name *')),
            const SizedBox(height: 10),
            TextField(controller: captainCtrl, decoration: const InputDecoration(labelText: 'Captain Name *')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.trim().isNotEmpty) {
                setState(() {
                  _teamsList.insert(0, {
                    'id': 't_${DateTime.now().millisecondsSinceEpoch}',
                    'name': nameCtrl.text.trim(),
                    'details': 'Cricket • Captain: ${captainCtrl.text.trim()}',
                    'isApproved': true,
                  });
                });
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Team registered & approved!'), backgroundColor: AppColors.primaryGreen),
                );
              }
            },
            child: const Text('Register Team'),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayersView(BuildContext context, dynamic data, bool isDark) {
    final pendingActions = (data.pendingActions as List<PendingActionItem>? ?? []);
    List<Map<String, dynamic>> allRosterPlayers = [];
    for (final pa in pendingActions) {
      if (pa.rosterPlayers != null) {
        for (final p in pa.rosterPlayers!) {
          allRosterPlayers.add({
            'name': p['name']?.toString() ?? 'Player',
            'role': p['role']?.toString() ?? 'Team Member',
            'team': pa.teamName ?? 'Registered Squad',
            'sport': pa.tournamentName ?? 'Tournament',
            'phone': p['contactNo']?.toString() ?? pa.captainMobile ?? 'N/A',
          });
        }
      }
    }
    allRosterPlayers.addAll(_playersList);

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Registered Players Directory', style: AppTypography.h2),
          const SizedBox(height: 6),
          Text('${allRosterPlayers.length} verified players registered across all events.'),
          const SizedBox(height: 16),
          Expanded(
            child: allRosterPlayers.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.person_search_outlined, size: 64, color: Colors.grey),
                        const SizedBox(height: 12),
                        const Text(
                          'No registered players found',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Verified players registered by team captains will be listed here.',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: allRosterPlayers.length,
                    itemBuilder: (ctx, index) {
                      final p = allRosterPlayers[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppColors.primary.withAlpha(30),
                            child: Text(
                              (p['name'] as String)[0].toUpperCase(),
                              style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
                            ),
                          ),
                          title: Text(p['name'] as String, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('${p['role']} • ${p['team']} (${p['sport']})'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Chip(
                                avatar: Icon(Icons.verified_user_rounded, size: 14, color: Colors.white),
                                label: Text('Verified', style: TextStyle(color: Colors.white, fontSize: 10)),
                                backgroundColor: AppColors.primaryGreen,
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                icon: const Icon(Icons.phone_outlined, size: 18),
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Contact: ${p['phone']}')),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildMatchesView(BuildContext context, dynamic data, bool isDark) {
    final matches = data.upcomingMatches as List? ?? [];

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text('Matches & Fixtures', style: AppTypography.h2),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryGreen),
                onPressed: () => context.push(AppRoutes.liveScoring.replaceAll(':id', matches.isNotEmpty ? matches.first.id : 'match_101')),
                icon: const Icon(Icons.score_rounded, color: Colors.white),
                label: const Text('Live Scorekeeper', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: matches.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.sports_soccer_outlined, size: 64, color: Colors.grey),
                        const SizedBox(height: 12),
                        const Text(
                          'No match fixtures created yet',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Generate match fixtures automatically or add custom match schedules for your tournaments.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () => _showFixtureOptionsDialog(context),
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Create Match Fixtures'),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: matches.length,
                    itemBuilder: (ctx, index) {
                      final m = matches[index];
                      return MatchCard(
                        match: m,
                        onViewMatch: () => context.push(AppRoutes.liveScoring.replaceAll(':id', m.id)),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildRulesView(BuildContext context, bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text('Tournament Rules & Regulations', style: AppTypography.h2),
              ),
              ElevatedButton.icon(
                onPressed: () => _showAddRuleDialog(context),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add Rule'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text('Configure official playing conditions and rules for all active tournaments.'),
          const SizedBox(height: 16),
          Expanded(
            child: _rulesConfig.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.gavel_outlined, size: 64, color: Colors.grey),
                        const SizedBox(height: 12),
                        const Text(
                          'No custom rules added yet',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Tap "Add Rule" to configure custom playing conditions for your events.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () => _showAddRuleDialog(context),
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Add Rule'),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: _rulesConfig.length,
                    itemBuilder: (ctx, index) {
                      final r = _rulesConfig[index];
                      final enabled = r['enabled'] as bool? ?? true;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: SwitchListTile(
                          title: Text(r['title'] as String, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(r['desc'] as String),
                          value: enabled,
                          onChanged: (val) {
                            setState(() {
                              _rulesConfig[index]['enabled'] = val;
                            });
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _showAddRuleDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Custom Regulation Rule'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Rule Title *')),
            const SizedBox(height: 10),
            TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Description *')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (titleCtrl.text.trim().isNotEmpty) {
                setState(() {
                  _rulesConfig.add({
                    'title': titleCtrl.text.trim(),
                    'desc': descCtrl.text.trim(),
                    'enabled': true,
                  });
                });
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Rule added to tournament regulations!'), backgroundColor: AppColors.primaryGreen),
                );
              }
            },
            child: const Text('Add Rule'),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsView(BuildContext context, bool isDark) {
    final authState = ref.watch(organizerAuthStateProvider);
    final org = authState.organizer;

    if (!_isSettingsInitialized && org != null) {
      _orgNameCtrl.text = org.organizationName.isNotEmpty ? org.organizationName : org.fullName;
      _orgBioCtrl.text = org.description ?? '';
      _orgCityCtrl.text = org.city;
      _orgStateCtrl.text = org.state ?? '';
      _orgMobileCtrl.text = org.mobileNumber;
      _isSettingsInitialized = true;
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Organization Settings & Profile', style: AppTypography.h2),
          const SizedBox(height: 6),
          const Text('Update your organization profile. Details save to the database and reflect in the Admin Panel.'),
          const SizedBox(height: 20),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Organization Profile Details', style: AppTypography.h3),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _orgNameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Organization / Business Name *',
                      prefixIcon: Icon(Icons.business_rounded),
                    ),
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _orgBioCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Organization Description / Bio',
                      hintText: 'Provide details about your sports organization...',
                      prefixIcon: Icon(Icons.description_rounded),
                    ),
                  ),
                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _orgCityCtrl,
                          decoration: const InputDecoration(
                            labelText: 'City / District',
                            prefixIcon: Icon(Icons.location_city_rounded),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _orgStateCtrl,
                          decoration: const InputDecoration(
                            labelText: 'State',
                            prefixIcon: Icon(Icons.map_rounded),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _orgMobileCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Contact Phone Number',
                      prefixIcon: Icon(Icons.phone_rounded),
                    ),
                  ),
                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: _isSavingSettings ? null : _saveSettings,
                      icon: _isSavingSettings
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.save_rounded),
                      label: Text(
                        _isSavingSettings ? 'Saving to Database...' : 'Save Organization Details',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveSettings() async {
    setState(() => _isSavingSettings = true);
    try {
      final apiClient = ref.read(apiClientProvider);
      final payload = {
        'name': _orgNameCtrl.text.trim(),
        'bio': _orgBioCtrl.text.trim(),
        'city': _orgCityCtrl.text.trim(),
        'state': _orgStateCtrl.text.trim(),
        'mobile': _orgMobileCtrl.text.trim().isNotEmpty ? _orgMobileCtrl.text.trim() : null,
      };
      await apiClient.patch('/users/me', data: payload);
      await ref.read(organizerAuthStateProvider.notifier).checkCurrentOrganizerSession();
      ref.invalidate(organizerDashboardDataProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Organization details saved & synced with database!'),
          backgroundColor: AppColors.primaryGreen,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save settings: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSavingSettings = false);
    }
  }
}
