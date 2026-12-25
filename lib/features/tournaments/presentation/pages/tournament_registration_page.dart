import 'dart:async';
import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/player_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/indian_cities.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../domain/entities/sport_role_info.dart';
import '../../domain/entities/tournament.dart';
import '../providers/tournament_providers.dart';
import '../../../organizer/presentation/providers/organizer_dashboard_provider.dart';
import '../../../organizer/presentation/pages/organizer_team_registrations_page.dart';
import '../../../payments/presentation/providers/payment_providers.dart';
import '../../../payments/presentation/widgets/top_up_and_pay_sheet.dart';
import '../../../payments/presentation/widgets/wallet_pin_dialog.dart';
import '../widgets/player_search_bottom_sheet.dart';
import '../widgets/tournament_registration_fee_card.dart';
import '../widgets/tournament_team_roster_card.dart';

import '../../../../core/localization/app_localizations.dart';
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
  String? _teamLogoBase64;
  bool _isSubmitting = false;
  bool _agreedToRules = true;

  Future<void> _pickTeamLogo() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      final mime = picked.mimeType ?? 'image/jpeg';
      final dataUri = 'data:$mime;base64,${base64Encode(bytes)}';
      if (mounted) {
        setState(() => _teamLogoBase64 = dataUri);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not pick team logo: $e')),
      );
    }
  }

  @override
  void dispose() {
    _teamNameController.dispose();
    _homeLocationController.dispose();
    _captainNameController.dispose();
    _cityFocusNode.dispose();
    super.dispose();
  }

  void _showSearchAndAddPlayerModal(Tournament tourn) {
    PlayerSearchBottomSheet.show(
      context,
      sportId: tourn.sportId,
      sportName: tourn.sportName,
      existingUserIds:
          _rosterPlayers.map((p) => p['userId'].toString()).toSet(),
      onPlayerAdded: (player) {
        final addedId = player['userId']?.toString();
        if (addedId != null &&
            _rosterPlayers.any((p) => p['userId']?.toString() == addedId)) {
          return;
        }
        setState(() {
          _rosterPlayers.add(player);
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    if (!_hasPrefilledCaptainName &&
        currentUser != null &&
        currentUser.name.isNotEmpty) {
      _captainNameController.text = currentUser.name;
      _hasPrefilledCaptainName = true;
    }

    final asyncTourn =
        ref.watch(tournamentDetailsProvider(widget.tournamentId));

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Captain Team Registration')),
        centerTitle: true,
      ),
      body: asyncTourn.when(
        data: (tourn) {
          if (tourn == null) {
            return Center(child: Text(context.tr('Tournament details not found.')));
          }

          if (!_hasPrefilledHomeCity && tourn.city.isNotEmpty) {
            _homeLocationController.text = tourn.city;
            _hasPrefilledHomeCity = true;
          }

          final availableRoles = getSportRoles(tourn.sportId, tourn.sportName);
          final sportIcon = getSportIcon(tourn.sportId, tourn.sportName);

          return SingleChildScrollView(
            padding: AppSpacing.insetAllMd,
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Banner Card
                  _buildHeaderBanner(tourn, sportIcon),
                  AppSpacing.gapLg,

                  // Section 1: Team Profile
                  _buildTeamProfileSection(),
                  AppSpacing.gapLg,

                  // Section 2: Team Roster & Registered Player Selection
                  _buildTeamRosterSection(tourn, availableRoles),
                  AppSpacing.gapLg,

                  // Section 3: Tournament Rules & Regulations
                  _buildRulesSection(tourn),
                  AppSpacing.gapLg,

                  // Section 4: Registration Fee & Payment Summary
                  Row(
                    children: [
                      const Icon(Icons.payments_rounded,
                          color: AppColors.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          context.tr('4. Registration Fee & Payment'),
                          style: AppTypography.h2,
                        ),
                      ),
                    ],
                  ),
                  AppSpacing.gapSm,
                  TournamentRegistrationFeeCard(tournament: tourn),
                  AppSpacing.gapLg,

                  if (!tourn.isRegistrationOpen) ...[
                    _buildClosedBanner(tourn),
                  ],

                  // Submit Registration Button with Wallet State
                  _buildSubmitButton(tourn),
                ],
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => AppErrorView(message: AppErrorView.friendlyMessage(err)),
      ),
    );
  }

  Widget _buildHeaderBanner(Tournament tourn, String sportIcon) {
    return Container(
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
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(40),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(sportIcon, style: const TextStyle(fontSize: 14)),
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
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  context.tr('Entry: ₹{entryFee}', {'entryFee': '${tourn.entryFee}'}),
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
            context.tr('Max Teams: {maxParticipants} • Location: {location}', {'maxParticipants': '${tourn.maxParticipants}', 'location': '${tourn.location}'}),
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
            child: Row(
              children: [
                Icon(Icons.verified_user_rounded,
                    size: 16, color: Colors.greenAccent),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    context.tr('PLAYXERA POLICY: Only registered users with verified Player IDs can be added to team rosters.'),
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTeamProfileSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.shield_rounded, color: AppColors.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(context.tr('1. Team Information'), style: AppTypography.h2),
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
                  decoration: InputDecoration(
                    labelText: context.tr('Team Name *'),
                    hintText: context.tr('e.g. Jaipur Strikers XI'),
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.shield_outlined),
                  ),
                  validator: (val) => (val == null || val.trim().isEmpty)
                      ? 'Team name is required'
                      : null,
                ),
                AppSpacing.gapMd,
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(10),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.primary.withAlpha(45)),
                  ),
                  child: Row(
                    children: [
                      PlayerAvatar(
                        name: _teamNameController.text.trim().isNotEmpty
                            ? _teamNameController.text.trim()
                            : 'Team',
                        imageUrl: _teamLogoBase64,
                        radius: 22,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.tr('Team Logo (Optional)'),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              context.tr('Shown in Organizer Dashboard & Live Scoring'),
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_teamLogoBase64 != null)
                        IconButton(
                          tooltip: context.tr('Remove Logo'),
                          onPressed: () => setState(() => _teamLogoBase64 = null),
                          icon: const Icon(Icons.close_rounded, size: 18, color: Colors.red),
                        ),
                      OutlinedButton.icon(
                        onPressed: _pickTeamLogo,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          visualDensity: VisualDensity.compact,
                        ),
                        icon: const Icon(Icons.upload_rounded, size: 15),
                        label: Text(
                          _teamLogoBase64 == null
                              ? context.tr('Add Logo')
                              : context.tr('Change'),
                          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
                AppSpacing.gapMd,
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _captainNameController,
                        decoration: InputDecoration(
                          labelText: context.tr('Captain Name *'),
                          hintText: context.tr('e.g. Rahul Sharma'),
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.person_outlined),
                        ),
                        validator: (val) => (val == null || val.trim().isEmpty)
                            ? 'Captain name is required'
                            : null,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          return RawAutocomplete<String>(
                            focusNode: _cityFocusNode,
                            textEditingController: _homeLocationController,
                            optionsBuilder:
                                (TextEditingValue textEditingValue) {
                              if (textEditingValue.text.isEmpty) {
                                return kIndianCities;
                              }
                              return kIndianCities.where((String city) => city
                                  .toLowerCase()
                                  .contains(
                                      textEditingValue.text.toLowerCase()));
                            },
                            onSelected: (String selection) {
                              _homeLocationController.text = selection;
                            },
                            fieldViewBuilder: (context, controller, focusNode,
                                onEditingComplete) {
                              return TextFormField(
                                controller: controller,
                                focusNode: focusNode,
                                decoration: InputDecoration(
                                  labelText: context.tr('Home City / Location'),
                                  border: OutlineInputBorder(),
                                  prefixIcon: Icon(Icons.location_on_outlined),
                                ),
                              );
                            },
                            optionsViewBuilder: (context, onSelected, options) {
                              return Align(
                                alignment: Alignment.topLeft,
                                child: Material(
                                  elevation: 4,
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    width: constraints.maxWidth,
                                    constraints:
                                        const BoxConstraints(maxHeight: 200),
                                    decoration: BoxDecoration(
                                      color: Theme.of(context).cardColor,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: ListView.builder(
                                      padding: EdgeInsets.zero,
                                      shrinkWrap: true,
                                      itemCount: options.length,
                                      itemBuilder:
                                          (BuildContext context, int index) {
                                        final String option =
                                            options.elementAt(index);
                                        return ListTile(
                                          dense: true,
                                          leading: const Icon(
                                            Icons.location_city_rounded,
                                            size: 16,
                                            color: AppColors.primary,
                                          ),
                                          title: Text(
                                            option,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          onTap: () => onSelected(option),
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
      ],
    );
  }

  Widget _buildTeamRosterSection(
      Tournament tourn, List<SportRoleInfo> availableRoles) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.groups_rounded, color: AppColors.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 6,
                children: [
                  Text(context.tr('2. Team Members'), style: AppTypography.h2),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(20),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      context.tr('{length} Players', {'length': '${_rosterPlayers.length}'}),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              icon: const Icon(Icons.person_add_alt_1_rounded, size: 16),
              label: Text(context.tr('+ Add Player')),
              onPressed: () => _showSearchAndAddPlayerModal(tourn),
            ),
          ],
        ),
        AppSpacing.gapSm,
        TournamentTeamRosterCard(
          rosterPlayers: _rosterPlayers,
          availableRoles: availableRoles,
          onAddPlayerPressed: () => _showSearchAndAddPlayerModal(tourn),
          onRoleChanged: (index, newRole) {
            setState(() {
              _rosterPlayers[index]['role'] = newRole.role;
              _rosterPlayers[index]['icon'] = newRole.icon;
            });
          },
          onRemovePlayer: (index) {
            setState(() {
              _rosterPlayers.removeAt(index);
            });
          },
        ),
      ],
    );
  }

  Widget _buildRulesSection(Tournament tourn) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.gavel_rounded, color: AppColors.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(context.tr('3. Tournament Rules & Regulations'),
                  style: AppTypography.h2),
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
                Text(
                  context.tr('Official Rules & Playing Conditions:'),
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
                        : context.tr('• Standard official tournament rules apply.\n• All players must present valid verified PlayXera IDs.\n• Unsportsmanlike conduct leads to team disqualification.'),
                    style: const TextStyle(fontSize: 12, height: 1.4),
                  ),
                ),
                const SizedBox(height: 10),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _agreedToRules,
                  title: Text(
                    context.tr('I have read and agree to comply with all official tournament rules & regulations.'),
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
      ],
    );
  }

  Widget _buildClosedBanner(Tournament tourn) {
    return Container(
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
                  ? context.tr('Registration Closed: Maximum team capacity ({maxTeams} teams) reached.', {'maxTeams': '${tourn.maxTeams}'})
                  : context.tr('Registration Closed: This tournament is no longer open for team registrations.'),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.red,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton(Tournament tourn) {
    return Consumer(
      builder: (context, ref, _) {
        final walletAsync = ref.watch(userWalletProvider);
        final currentWallet = walletAsync.asData?.value;
        final balance = currentWallet?.balance ?? 0.0;
        final hasEnough = tourn.entryFee == 0 || balance >= tourn.entryFee;
        final shortfall = (currentWallet != null && !hasEnough)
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
                  ? context.tr('Processing Registration...')
                  : (tourn.isRegistrationFull
                      ? 'Registration Full (${tourn.maxTeams}/${tourn.maxTeams})'
                      : (!tourn.isRegistrationOpen
                          ? 'Registration Closed'
                          : (tourn.entryFee == 0
                              ? 'Submit Registration (Free)'
                              : (hasEnough
                                  ? 'Pay ₹${tourn.entryFee} via Wallet & Register'
                                  : 'Add ₹${shortfall.toStringAsFixed(0)} to Wallet & Pay')))),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            onPressed: (_isSubmitting || !tourn.isRegistrationOpen)
                ? null
                : () => _handleRegistrationSubmit(tourn),
          ),
        );
      },
    );
  }

  Future<void> _handleRegistrationSubmit(Tournament tourn) async {
    if (!_formKey.currentState!.validate()) return;

    if (!_agreedToRules) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              context.tr('Please check the box to agree to official tournament rules & regulations.')),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_rosterPlayers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              context.tr('Please add at least 1 registered Playxera player to your team roster.')),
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
              content: Text(context.tr('Wallet payment failed: {e}', {'e': '$e'})),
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
        logo: _teamLogoBase64,
        homeLocation: _homeLocationController.text.trim(),
        playerUserIds: playerIds,
        rosterDetails: _rosterPlayers,
        paymentMethod: paymentMethod,
        paymentTransactionId: paymentTransactionId,
        amountPaid: amountPaid,
      );

      ref.invalidate(myRegistrationsProvider);
      ref.invalidate(tournamentsListProvider);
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
                ? context.tr('Registration & Entry Fee of ₹{toStringAsFixed} paid successfully! Team is registered.', {'toStringAsFixed': '${amountPaid.toStringAsFixed(0)}'})
                : context.tr('Team "{trim}" registration submitted! Status: PENDING_APPROVAL', {'trim': '${_teamNameController.text.trim()}'}),
          ),
          backgroundColor: Colors.green,
        ),
      );

      context.pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('Registration failed: {e}', {'e': '$e'})),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
