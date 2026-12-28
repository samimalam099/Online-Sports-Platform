import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/widgets/export_excel_sheet.dart';
import '../providers/organizer_auth_providers.dart';
import '../providers/organizer_dashboard_provider.dart';
import '../../domain/entities/organizer_dashboard_data.dart';
import '../../../tournaments/presentation/providers/tournament_providers.dart';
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
    if (tabKey == 'excel_export') {
      ExcelExportSheet.show(
        context,
        role: ExportDashboardRole.organizer,
      );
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
        title: Text(ctx.tr('Confirm Logout')),
        content: Text(
            ctx.tr('Are you sure you want to log out of PlayXera Organizer Hub?')),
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
          content: Text(context.tr('Registration {status} successfully!', {'status': context.tr(status.toLowerCase())})),
          backgroundColor:
              status == 'APPROVED' ? AppColors.primaryGreen : Colors.red,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('Failed to update registration: {error}', {'error': '$e'})),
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
        SnackBar(
          content: Text(context.tr('No active tournaments found to generate fixtures.')),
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
              title: Row(
                children: [
                  const Icon(Icons.account_tree_rounded, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Expanded(child: Text(ctx.tr('Generate Fixtures & Draws'))),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ctx.tr('Select a tournament to auto-generate match fixtures based on approved registered teams.'),
                    style: const TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    value: selectedTournamentId,
                    decoration: InputDecoration(
                      labelText: ctx.tr('Select Tournament'),
                      border: const OutlineInputBorder(),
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
                  child: Text(ctx.tr('Cancel')),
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
                            final messenger = ScaffoldMessenger.of(context);
                            final fallbackMsg = context.tr('Fixtures generated successfully!');
                            Navigator.pop(ctx);
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text(
                                    res['message']?.toString() ?? fallbackMsg),
                                backgroundColor: AppColors.primaryGreen,
                              ),
                            );
                            _onSelectTab('matches');
                          } catch (e) {
                            if (!mounted) return;
                            setDialogState(() => isGenerating = false);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(context.tr('Failed to generate fixtures: {error}', {'error': '$e'})),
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
                  label: Text(isGenerating ? ctx.tr('Generating...') : ctx.tr('Generate Fixtures')),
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
                Text(
                  ctx.tr('Match Fixtures & Scheduling'),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  ctx.tr('Choose how you want to schedule match fixtures for your tournament.'),
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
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
                  title: Text(ctx.tr('Auto-Generate Draws & Fixtures'), style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(ctx.tr('Automatically pair approved teams into tournament draws')),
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
                  title: Text(ctx.tr('Add Custom Match Fixture (Manual)'), style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(ctx.tr('Manually select registered teams, date, venue & round/group')),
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
        SnackBar(
          content: Text(context.tr('No active tournaments found.')),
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
              title: Row(
                children: [
                  const Icon(Icons.sports_soccer_rounded, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Expanded(child: Text(ctx.tr('Create Custom Match Fixture'))),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      value: selectedTournamentId,
                      decoration: InputDecoration(
                        labelText: ctx.tr('Select Tournament *'),
                        border: const OutlineInputBorder(),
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
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: ctx.tr('Select Home Team (Team A) *'),
                          prefixIcon: const Icon(Icons.shield_outlined),
                          border: const OutlineInputBorder(),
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
                      decoration: InputDecoration(
                        labelText: ctx.tr('Home Team Name (Team A) *'),
                        hintText: ctx.tr('Or type custom team name...'),
                        prefixIcon: const Icon(Icons.edit_note_rounded),
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Team B Selector
                    if (registeredTeamNames.isNotEmpty) ...[
                      DropdownButtonFormField<String>(
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: ctx.tr('Select Away Team (Team B) *'),
                          prefixIcon: const Icon(Icons.shield_outlined),
                          border: const OutlineInputBorder(),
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
                      decoration: InputDecoration(
                        labelText: ctx.tr('Away Team Name (Team B) *'),
                        hintText: ctx.tr('Or type custom team name...'),
                        prefixIcon: const Icon(Icons.edit_note_rounded),
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),

                    TextField(
                      controller: roundCtrl,
                      decoration: InputDecoration(
                        labelText: ctx.tr('Round / Group (e.g. Semi-Final, Match 1)'),
                        prefixIcon: const Icon(Icons.emoji_events_outlined),
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: venueCtrl,
                      decoration: InputDecoration(
                        labelText: ctx.tr('Venue / Stadium'),
                        prefixIcon: const Icon(Icons.place_outlined),
                        border: const OutlineInputBorder(),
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
                          if (!context.mounted) return;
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
                        decoration: InputDecoration(
                          labelText: ctx.tr('Match Date & Time *'),
                          prefixIcon: const Icon(Icons.calendar_today_rounded),
                          border: const OutlineInputBorder(),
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
                  child: Text(ctx.tr('Cancel')),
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
                              SnackBar(
                                content: Text(ctx.tr('Please enter both Team A and Team B names.')),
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
                            final messenger = ScaffoldMessenger.of(context);
                            final okMsg = context.tr('Custom match fixture created successfully!');
                            Navigator.pop(ctx);
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text(okMsg),
                                backgroundColor: AppColors.primaryGreen,
                              ),
                            );
                            _onSelectTab('matches');
                          } catch (e) {
                            setDialogState(() => isSaving = false);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(context.tr('Failed to create custom fixture: {error}', {'error': '$e'})),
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
                  label: Text(isSaving ? ctx.tr('Creating...') : ctx.tr('Create Fixture')),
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
            SnackBar(
              content: Text(context.tr('Press back again to exit Playxera Organizer Hub')),
              duration: const Duration(seconds: 2),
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
                              Text(context.tr('Failed to load dashboard data: {error}', {'error': '$err'})),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: () => ref.refresh(
                                    organizerDashboardDataProvider),
                                child: Text(context.tr('Retry')),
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
                        Text(
                          context.tr('Welcome Back, Organizer! 🏆'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          context.tr('Manage your tournaments, approve teams, schedule fixtures, and publish live results.'),
                          style: const TextStyle(color: Colors.white70, fontSize: 13),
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
                              label: Text(
                                context.tr('Create New Event'),
                                style: const TextStyle(fontWeight: FontWeight.bold),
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


            const SizedBox(height: 24),

            // 1. Statistics Section Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withAlpha(20),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.analytics_rounded,
                        size: 18,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(context.tr('Tournament Statistics'), style: AppTypography.h3),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white12 : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    context.tr('Season 2026'),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white70 : const Color(0xFF64748B),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Symmetrical 8-KPI Organized Cards Grid (4 Pairs: Events, Teams/Players, Matches, Action/Finance)
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: statCrossAxisCount,
              childAspectRatio: screenWidth < 600 ? 1.22 : 1.3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
                // Pair 1: Tournaments
                StatCard(
                  title: context.tr('Total Events'),
                  value: '${data.totalEvents}',
                  description: context.tr('Hosted Season 2026'),
                  icon: Icons.emoji_events_rounded,
                  color: const Color(0xFF0E395B),
                  onViewDetails: () => StatDetailModal.show(context, type: StatType.totalEvents, data: data),
                ),
                StatCard(
                  title: context.tr('Active Events'),
                  value: '${data.activeEvents}',
                  description: context.tr('Currently Running'),
                  icon: Icons.bolt_rounded,
                  color: AppColors.primaryGreen,
                  onViewDetails: () => StatDetailModal.show(context, type: StatType.activeEvents, data: data),
                ),

                // Pair 2: Teams & Players Roster
                StatCard(
                  title: context.tr('Registered Teams'),
                  value: '${data.registeredTeamsCount}',
                  description: context.tr('Verified Squads'),
                  icon: Icons.groups_rounded,
                  color: Colors.purple,
                  onViewDetails: () => StatDetailModal.show(context, type: StatType.registeredTeams, data: data),
                ),
                StatCard(
                  title: context.tr('Registered Players'),
                  value: '${data.registeredPlayersCount}',
                  description: context.tr('Active Rosters'),
                  icon: Icons.person_rounded,
                  color: Colors.teal,
                  onViewDetails: () => StatDetailModal.show(context, type: StatType.registeredPlayers, data: data),
                ),

                // Pair 3: Matches & Fixtures
                StatCard(
                  title: context.tr('Upcoming Matches'),
                  value: '${data.upcomingMatchesCount}',
                  description: context.tr('Scheduled Fixtures'),
                  icon: Icons.calendar_month_rounded,
                  color: Colors.orange,
                  onViewDetails: () => StatDetailModal.show(context, type: StatType.upcomingMatches, data: data),
                ),
                StatCard(
                  title: context.tr('Completed Matches'),
                  value: '${data.completedMatchesCount}',
                  description: context.tr('Results Validated'),
                  icon: Icons.check_circle_rounded,
                  color: Colors.blue,
                  onViewDetails: () => StatDetailModal.show(context, type: StatType.completedMatches, data: data),
                ),

                // Pair 4: Action Approvals & Organizer Wallet (Balances Row 4 completely!)
                StatCard(
                  title: context.tr('Pending Approvals'),
                  value: '${data.pendingApprovalsCount}',
                  description: context.tr('Awaiting Verification'),
                  icon: Icons.pending_actions_rounded,
                  color: Colors.deepOrange,
                  onViewDetails: () => StatDetailModal.show(context, type: StatType.pendingApprovals, data: data),
                ),
                StatCard(
                  title: context.tr('Total Matches'),
                  value: '${data.upcomingMatchesCount + data.completedMatchesCount}',
                  description: context.tr('All Tournament Fixtures'),
                  icon: Icons.sports_score_rounded,
                  color: const Color(0xFF6366F1),
                  onViewDetails: () => StatDetailModal.show(context, type: StatType.totalMatches, data: data),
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
                          Text(context.tr('Upcoming Events'), style: AppTypography.h3),
                          TextButton(
                            onPressed: () => _onSelectTab('events'),
                            child: Text(context.tr('View All Events')),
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
                          Text(context.tr('Upcoming Matches'), style: AppTypography.h3),
                          TextButton(
                            onPressed: () => _onSelectTab('matches'),
                            child: Text(context.tr('View All Matches')),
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
                        Text(context.tr('Pending Actions'), style: AppTypography.h3),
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
              Text(context.tr('Pending Actions'), style: AppTypography.h3),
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
                child: Text(context.tr('My Events & Tournaments'), style: AppTypography.h2),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                onPressed: () => context.push(AppRoutes.organizerEventsCreate),
                icon: const Icon(Icons.add_rounded, color: Colors.white),
                label: Text(context.tr('create_event'), style: const TextStyle(color: Colors.white)),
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
                        Text(context.tr('No events found'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        Text(context.tr('Create your first tournament event to receive team registrations.')),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () => context.push(AppRoutes.organizerEventsCreate),
                          icon: const Icon(Icons.add_circle_outline_rounded),
                          label: Text(context.tr('Create New Event')),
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
        title: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: Colors.red),
            const SizedBox(width: 8),
            Text(ctx.tr('Delete Event')),
          ],
        ),
        content: Text(ctx.tr('Are you sure you want to delete "{title}"? This action cannot be undone.', {'title': event.title})),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(ctx.tr('Cancel')),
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
                    content: Text(context.tr('Event "{title}" deleted successfully!', {'title': event.title})),
                    backgroundColor: Colors.red,
                  ),
                );
              } catch (e) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(context.tr('Failed to delete event: {error}', {'error': '$e'})),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: Text(ctx.tr('Delete')),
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
                child: Text(context.tr('Registered Teams & Approvals'), style: AppTypography.h2),
              ),
              ElevatedButton.icon(
                onPressed: () => _showAddTeamDialog(context),
                icon: const Icon(Icons.group_add_rounded),
                label: Text(context.tr('Add Team')),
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
                        Text(
                          context.tr('No registered teams yet'),
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          context.tr('Teams that register for your events will appear here for verification and approval.'),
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
                            subtitle: Text('${pa.tournamentName ?? context.tr("Tournament")} • ${context.tr("Captain")}: ${pa.captainName ?? context.tr("Specified")}'),
                            trailing: pa.isApproved
                                ? Chip(
                                    label: Text(context.tr('Approved'), style: const TextStyle(color: Colors.white, fontSize: 11)),
                                    backgroundColor: AppColors.primaryGreen,
                                  )
                                : ElevatedButton(
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.deepOrange),
                                    onPressed: () {
                                      if (pa.tournamentId != null && pa.tournamentId!.isNotEmpty) {
                                        _handleUpdateRegistration(pa.tournamentId!, pa.id, 'APPROVED');
                                      }
                                    },
                                    child: Text(context.tr('Approve Team'), style: const TextStyle(color: Colors.white)),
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
                                ? Chip(
                                    label: Text(context.tr('Approved'), style: const TextStyle(color: Colors.white, fontSize: 11)),
                                    backgroundColor: AppColors.primaryGreen,
                                  )
                                : ElevatedButton(
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.deepOrange),
                                    onPressed: () {
                                      setState(() {
                                        t['isApproved'] = true;
                                      });
                                    },
                                    child: Text(context.tr('Approve Team'), style: const TextStyle(color: Colors.white)),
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
        title: Text(ctx.tr('Register New Team')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: InputDecoration(labelText: ctx.tr('Team Name *'))),
            const SizedBox(height: 10),
            TextField(controller: captainCtrl, decoration: InputDecoration(labelText: ctx.tr('Captain Name *'))),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(ctx.tr('Cancel'))),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.trim().isNotEmpty) {
                setState(() {
                  _teamsList.insert(0, {
                    'id': 't_${DateTime.now().millisecondsSinceEpoch}',
                    'name': nameCtrl.text.trim(),
                    'details': '${context.tr("Cricket")} • ${context.tr("Captain")}: ${captainCtrl.text.trim()}',
                    'isApproved': true,
                  });
                });
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(context.tr('Team registered & approved!')), backgroundColor: AppColors.primaryGreen),
                );
              }
            },
            child: Text(ctx.tr('Register Team')),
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
            'name': p['name']?.toString() ?? context.tr('Player'),
            'role': p['role']?.toString() ?? context.tr('Team Member'),
            'team': pa.teamName ?? context.tr('Registered Squad'),
            'sport': pa.tournamentName ?? context.tr('Tournament'),
            'phone': p['contactNo']?.toString() ?? pa.captainMobile ?? context.tr('N/A'),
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
          Text(context.tr('Registered Players Directory'), style: AppTypography.h2),
          const SizedBox(height: 6),
          Text(context.tr('{count} verified players registered across all events.', {'count': '${allRosterPlayers.length}'})),
          const SizedBox(height: 16),
          Expanded(
            child: allRosterPlayers.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.person_search_outlined, size: 64, color: Colors.grey),
                        const SizedBox(height: 12),
                        Text(
                          context.tr('No registered players found'),
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          context.tr('Verified players registered by team captains will be listed here.'),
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
                              Chip(
                                avatar: const Icon(Icons.verified_user_rounded, size: 14, color: Colors.white),
                                label: Text(context.tr('Verified'), style: const TextStyle(color: Colors.white, fontSize: 10)),
                                backgroundColor: AppColors.primaryGreen,
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                icon: const Icon(Icons.phone_outlined, size: 18),
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(context.tr('Contact: {phone}', {'phone': '${p['phone']}'}))),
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
                child: Text(context.tr('Matches & Fixtures'), style: AppTypography.h2),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryGreen),
                onPressed: () {
                  if (matches.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(context.tr('No match fixtures created yet. Create a fixture first.')),
                      ),
                    );
                    return;
                  }
                  context.push(AppRoutes.liveScoring.replaceAll(':id', matches.first.id));
                },
                icon: const Icon(Icons.score_rounded, color: Colors.white),
                label: Text(context.tr('Live Scorekeeper'), style: const TextStyle(color: Colors.white)),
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
                        Text(
                          context.tr('No match fixtures created yet'),
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          context.tr('Generate match fixtures automatically or add custom match schedules for your tournaments.'),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () => _showFixtureOptionsDialog(context),
                          icon: const Icon(Icons.add_rounded),
                          label: Text(context.tr('Create Match Fixtures')),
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
                child: Text(context.tr('Tournament Rules & Regulations'), style: AppTypography.h2),
              ),
              ElevatedButton.icon(
                onPressed: () => _showAddRuleDialog(context),
                icon: const Icon(Icons.add_rounded),
                label: Text(context.tr('Add Rule')),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(context.tr('Configure official playing conditions and rules for all active tournaments.')),
          const SizedBox(height: 16),
          Expanded(
            child: _rulesConfig.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.gavel_outlined, size: 64, color: Colors.grey),
                        const SizedBox(height: 12),
                        Text(
                          context.tr('No custom rules added yet'),
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          context.tr('Tap "Add Rule" to configure custom playing conditions for your events.'),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () => _showAddRuleDialog(context),
                          icon: const Icon(Icons.add_rounded),
                          label: Text(context.tr('Add Rule')),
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
        title: Text(ctx.tr('Add Custom Regulation Rule')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleCtrl, decoration: InputDecoration(labelText: ctx.tr('Rule Title *'))),
            const SizedBox(height: 10),
            TextField(controller: descCtrl, decoration: InputDecoration(labelText: ctx.tr('Description *'))),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(ctx.tr('Cancel'))),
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
                  SnackBar(content: Text(context.tr('Rule added to tournament regulations!')), backgroundColor: AppColors.primaryGreen),
                );
              }
            },
            child: Text(ctx.tr('Add Rule')),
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
          Text(context.tr('Organization Settings & Profile'), style: AppTypography.h2),
          const SizedBox(height: 6),
          Text(context.tr('Update your organization profile. Details save to the database and reflect in the Admin Panel.')),
          const SizedBox(height: 20),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.tr('Organization Profile Details'), style: AppTypography.h3),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _orgNameCtrl,
                    decoration: InputDecoration(
                      labelText: context.tr('Organization / Business Name *'),
                      prefixIcon: const Icon(Icons.business_rounded),
                    ),
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _orgBioCtrl,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: context.tr('Organization Description / Bio'),
                      hintText: context.tr('Provide details about your sports organization...'),
                      prefixIcon: const Icon(Icons.description_rounded),
                    ),
                  ),
                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _orgCityCtrl,
                          decoration: InputDecoration(
                            labelText: context.tr('City / District'),
                            prefixIcon: const Icon(Icons.location_city_rounded),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _orgStateCtrl,
                          decoration: InputDecoration(
                            labelText: context.tr('State'),
                            prefixIcon: const Icon(Icons.map_rounded),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _orgMobileCtrl,
                    decoration: InputDecoration(
                      labelText: context.tr('Contact Phone Number'),
                      prefixIcon: const Icon(Icons.phone_rounded),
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
                        _isSavingSettings ? context.tr('Saving to Database...') : context.tr('Save Organization Details'),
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
        SnackBar(
          content: Text(context.tr('Organization details saved & synced with database!')),
          backgroundColor: AppColors.primaryGreen,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('Failed to save settings: {error}', {'error': '$e'})),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSavingSettings = false);
    }
  }
}
