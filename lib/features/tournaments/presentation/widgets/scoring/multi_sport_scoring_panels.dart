import 'package:flutter/material.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../core/widgets/player_avatar.dart';

import '../../../../../core/localization/app_localizations.dart';
class ActiveTeamSelector extends StatelessWidget {
  final bool isHomeTeamSelected;
  final String homeTeamName;
  final String awayTeamName;
  final ValueChanged<bool> onTeamSelected;

  const ActiveTeamSelector({
    super.key,
    required this.isHomeTeamSelected,
    required this.homeTeamName,
    required this.awayTeamName,
    required this.onTeamSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.grey.withAlpha(25),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withAlpha(40)),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () => onTeamSelected(true),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                decoration: BoxDecoration(
                  color: isHomeTeamSelected
                      ? AppColors.primary
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isHomeTeamSelected
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked,
                      size: 15,
                      color: isHomeTeamSelected ? Colors.white : Colors.grey,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        homeTeamName,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: isHomeTeamSelected
                              ? Colors.white
                              : Colors.grey[800],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: InkWell(
              onTap: () => onTeamSelected(false),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                decoration: BoxDecoration(
                  color: !isHomeTeamSelected
                      ? AppColors.primary
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      !isHomeTeamSelected
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked,
                      size: 15,
                      color: !isHomeTeamSelected ? Colors.white : Colors.grey,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        awayTeamName,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: !isHomeTeamSelected
                              ? Colors.white
                              : Colors.grey[800],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ActivePlayerScorerSelector extends StatelessWidget {
  final bool isHomeTeamSelected;
  final String homeTeamId;
  final String awayTeamId;
  final List<Map<String, dynamic>> registeredPlayers;
  final String? selectedScorerId;
  final ValueChanged<String> onScorerChanged;

  const ActivePlayerScorerSelector({
    super.key,
    required this.isHomeTeamSelected,
    required this.homeTeamId,
    required this.awayTeamId,
    required this.registeredPlayers,
    required this.selectedScorerId,
    required this.onScorerChanged,
  });

  @override
  Widget build(BuildContext context) {
    final activeTeamId = isHomeTeamSelected ? homeTeamId : awayTeamId;
    final teamPlayers = registeredPlayers
        .where((p) => p['teamId'] == activeTeamId || activeTeamId.isEmpty)
        .toList();
    if (teamPlayers.isEmpty) return const SizedBox.shrink();

    final effectiveScorerId = (selectedScorerId != null &&
            teamPlayers.any((p) => p['id']?.toString() == selectedScorerId))
        ? selectedScorerId
        : teamPlayers.first['id']?.toString();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr('ATTRIBUTED PLAYER (SELECT WHO SCORED / ACTED)'),
          style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
              letterSpacing: 0.6),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.primary.withAlpha(12),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.primary.withAlpha(40)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: effectiveScorerId,
              isExpanded: true,
              items: teamPlayers.map((p) {
                final pName = p['name'] ?? 'Player';
                final pRole = p['role'] ?? 'Player';
                final pAvatar = (p['avatar'] ?? p['profileImage'] ?? p['photoUrl'])?.toString();
                return DropdownMenuItem<String>(
                  value: p['id']?.toString(),
                  child: Row(
                    children: [
                      PlayerAvatar(
                        name: pName.toString(),
                        imageUrl: pAvatar,
                        radius: 13,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          pName,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 13),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withAlpha(20),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          pRole,
                          style: const TextStyle(
                              fontSize: 10,
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) onScorerChanged(val);
              },
            ),
          ),
        ),
        const SizedBox(height: 14),
      ],
    );
  }
}

class FootballScoringPanel extends StatelessWidget {
  final bool isOrganizer;
  final bool isHomeTeamSelected;
  final String homeTeamName;
  final String awayTeamName;
  final String homeTeamId;
  final String awayTeamId;
  final List<Map<String, dynamic>> registeredPlayers;
  final String? selectedScorerId;
  final String matchPeriod;
  final ValueChanged<bool> onTeamSelected;
  final ValueChanged<String> onPeriodChanged;
  final ValueChanged<String> onScorerChanged;
  final void Function({required String eventType, required int eventValue})
      onSendScoringEvent;
  final VoidCallback onUndoLastEvent;

  const FootballScoringPanel({
    super.key,
    required this.isOrganizer,
    required this.isHomeTeamSelected,
    required this.homeTeamName,
    required this.awayTeamName,
    required this.homeTeamId,
    required this.awayTeamId,
    required this.registeredPlayers,
    required this.selectedScorerId,
    required this.matchPeriod,
    required this.onTeamSelected,
    required this.onPeriodChanged,
    required this.onScorerChanged,
    required this.onSendScoringEvent,
    required this.onUndoLastEvent,
  });

  @override
  Widget build(BuildContext context) {
    final activeTeamName = isHomeTeamSelected ? homeTeamName : awayTeamName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.tr('ACTIVE TEAM FOR SCORING'),
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                letterSpacing: 0.6)),
        const SizedBox(height: 8),
        ActiveTeamSelector(
          isHomeTeamSelected: isHomeTeamSelected,
          homeTeamName: homeTeamName,
          awayTeamName: awayTeamName,
          onTeamSelected: onTeamSelected,
        ),
        const SizedBox(height: 12),
        ActivePlayerScorerSelector(
          isHomeTeamSelected: isHomeTeamSelected,
          homeTeamId: homeTeamId,
          awayTeamId: awayTeamId,
          registeredPlayers: registeredPlayers,
          selectedScorerId: selectedScorerId,
          onScorerChanged: onScorerChanged,
        ),
        const SizedBox(height: 8),
        Text(context.tr('MATCH PERIOD'),
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                letterSpacing: 0.6)),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              '1st Half',
              'Halftime',
              '2nd Half',
              'Extra Time',
              'Full Time'
            ].map((period) {
              final isSel = matchPeriod == period;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text(period,
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight:
                              isSel ? FontWeight.bold : FontWeight.normal)),
                  selected: isSel,
                  onSelected: (val) {
                    if (val) onPeriodChanged(period);
                  },
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),
        Text(context.tr('MATCH ACTIONS ({activeTeamName})', {'activeTeamName': '$activeTeamName'}),
            style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                letterSpacing: 0.6)),
        const SizedBox(height: 10),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          childAspectRatio: 2.8,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          children: [
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'GOAL', eventValue: 1),
              icon: const Icon(Icons.sports_soccer_rounded, size: 18),
              label: Text(context.tr('⚽ Goal (+1)'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal, foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'PENALTY', eventValue: 1),
              icon: const Icon(Icons.gps_fixed_rounded, size: 18),
              label: Text(context.tr('🎯 Penalty (+1)'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber[800],
                  foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'YELLOW_CARD', eventValue: 0),
              icon: const Icon(Icons.style_rounded, size: 18),
              label: Text(context.tr('🟨 Yellow Card'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[700],
                  foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'RED_CARD', eventValue: 0),
              icon: const Icon(Icons.style_rounded, size: 18),
              label: Text(context.tr('🟥 Red Card'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'OWN_GOAL', eventValue: 1),
              icon: const Icon(Icons.undo_rounded, size: 18),
              label: Text(context.tr('↩️ Own Goal'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueGrey,
                  foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'CORNER', eventValue: 0),
              icon: const Icon(Icons.flag_rounded, size: 18),
              label: Text(context.tr('🚩 Corner Kick'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                onPressed: () =>
                    onSendScoringEvent(eventType: 'DEDUCT', eventValue: 1),
                icon: const Icon(Icons.remove_circle_outline, size: 16),
                label: Text(context.tr('-1 Goal (Deduct)'),
                    style: TextStyle(fontSize: 11)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onUndoLastEvent,
                icon: const Icon(Icons.undo, size: 16),
                label: Text(context.tr('Undo Last Event'),
                    style: TextStyle(fontSize: 11)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class BasketballScoringPanel extends StatelessWidget {
  final bool isOrganizer;
  final bool isHomeTeamSelected;
  final String homeTeamName;
  final String awayTeamName;
  final String homeTeamId;
  final String awayTeamId;
  final List<Map<String, dynamic>> registeredPlayers;
  final String? selectedScorerId;
  final String matchPeriod;
  final ValueChanged<bool> onTeamSelected;
  final ValueChanged<String> onPeriodChanged;
  final ValueChanged<String> onScorerChanged;
  final void Function({required String eventType, required int eventValue})
      onSendScoringEvent;
  final VoidCallback onUndoLastEvent;

  const BasketballScoringPanel({
    super.key,
    required this.isOrganizer,
    required this.isHomeTeamSelected,
    required this.homeTeamName,
    required this.awayTeamName,
    required this.homeTeamId,
    required this.awayTeamId,
    required this.registeredPlayers,
    required this.selectedScorerId,
    required this.matchPeriod,
    required this.onTeamSelected,
    required this.onPeriodChanged,
    required this.onScorerChanged,
    required this.onSendScoringEvent,
    required this.onUndoLastEvent,
  });

  @override
  Widget build(BuildContext context) {
    final activeTeamName = isHomeTeamSelected ? homeTeamName : awayTeamName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.tr('ACTIVE TEAM FOR SCORING'),
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                letterSpacing: 0.6)),
        const SizedBox(height: 8),
        ActiveTeamSelector(
          isHomeTeamSelected: isHomeTeamSelected,
          homeTeamName: homeTeamName,
          awayTeamName: awayTeamName,
          onTeamSelected: onTeamSelected,
        ),
        const SizedBox(height: 12),
        ActivePlayerScorerSelector(
          isHomeTeamSelected: isHomeTeamSelected,
          homeTeamId: homeTeamId,
          awayTeamId: awayTeamId,
          registeredPlayers: registeredPlayers,
          selectedScorerId: selectedScorerId,
          onScorerChanged: onScorerChanged,
        ),
        const SizedBox(height: 8),
        Text(context.tr('QUARTER / PERIOD'),
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                letterSpacing: 0.6)),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: ['Q1', 'Q2', 'Halftime', 'Q3', 'Q4', 'Overtime', 'Final']
                .map((quarter) {
              final isSel = matchPeriod == quarter;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text(quarter,
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight:
                              isSel ? FontWeight.bold : FontWeight.normal)),
                  selected: isSel,
                  onSelected: (val) {
                    if (val) onPeriodChanged(quarter);
                  },
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),
        Text(context.tr('BASKETBALL POINTS ({activeTeamName})', {'activeTeamName': '$activeTeamName'}),
            style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                letterSpacing: 0.6)),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () =>
                    onSendScoringEvent(eventType: 'SCORE', eventValue: 1),
                child: Column(
                  children: [
                    Text('+1',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                    Text(context.tr('Free Throw'), style: TextStyle(fontSize: 10)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () =>
                    onSendScoringEvent(eventType: 'SCORE', eventValue: 2),
                child: Column(
                  children: [
                    Text('+2',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                    Text(context.tr('Field Goal'), style: TextStyle(fontSize: 10)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () =>
                    onSendScoringEvent(eventType: 'SCORE', eventValue: 3),
                child: Column(
                  children: [
                    Text('+3',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                    Text(context.tr('3-Pointer'), style: TextStyle(fontSize: 10)),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber[800],
                    foregroundColor: Colors.white),
                onPressed: () =>
                    onSendScoringEvent(eventType: 'FOUL', eventValue: 0),
                icon: const Icon(Icons.warning_amber_rounded, size: 16),
                label: Text(context.tr('Team Foul'), style: TextStyle(fontSize: 11)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueGrey,
                    foregroundColor: Colors.white),
                onPressed: () =>
                    onSendScoringEvent(eventType: 'TIMEOUT', eventValue: 0),
                icon: const Icon(Icons.pause_circle_outline, size: 16),
                label: Text(context.tr('Timeout'), style: TextStyle(fontSize: 11)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                onPressed: () =>
                    onSendScoringEvent(eventType: 'DEDUCT', eventValue: 1),
                icon: const Icon(Icons.remove_circle_outline, size: 16),
                label: Text(context.tr('-1 Pt'), style: TextStyle(fontSize: 11)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onUndoLastEvent,
                icon: const Icon(Icons.undo, size: 16),
                label: Text(context.tr('Undo Last Event'),
                    style: TextStyle(fontSize: 11)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class BadmintonTennisScoringPanel extends StatelessWidget {
  final bool isOrganizer;
  final bool isHomeTeamSelected;
  final String homeTeamName;
  final String awayTeamName;
  final String homeTeamId;
  final String awayTeamId;
  final List<Map<String, dynamic>> registeredPlayers;
  final String? selectedScorerId;
  final String matchPeriod;
  final ValueChanged<bool> onTeamSelected;
  final ValueChanged<String> onPeriodChanged;
  final ValueChanged<String> onScorerChanged;
  final void Function({required String eventType, required int eventValue})
      onSendScoringEvent;
  final VoidCallback onUndoLastEvent;

  const BadmintonTennisScoringPanel({
    super.key,
    required this.isOrganizer,
    required this.isHomeTeamSelected,
    required this.homeTeamName,
    required this.awayTeamName,
    required this.homeTeamId,
    required this.awayTeamId,
    required this.registeredPlayers,
    required this.selectedScorerId,
    required this.matchPeriod,
    required this.onTeamSelected,
    required this.onPeriodChanged,
    required this.onScorerChanged,
    required this.onSendScoringEvent,
    required this.onUndoLastEvent,
  });

  @override
  Widget build(BuildContext context) {
    final activeTeamName = isHomeTeamSelected ? homeTeamName : awayTeamName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.tr('ACTIVE PLAYER / TEAM FOR SCORING'),
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                letterSpacing: 0.6)),
        const SizedBox(height: 8),
        ActiveTeamSelector(
          isHomeTeamSelected: isHomeTeamSelected,
          homeTeamName: homeTeamName,
          awayTeamName: awayTeamName,
          onTeamSelected: onTeamSelected,
        ),
        const SizedBox(height: 12),
        ActivePlayerScorerSelector(
          isHomeTeamSelected: isHomeTeamSelected,
          homeTeamId: homeTeamId,
          awayTeamId: awayTeamId,
          registeredPlayers: registeredPlayers,
          selectedScorerId: selectedScorerId,
          onScorerChanged: onScorerChanged,
        ),
        const SizedBox(height: 8),
        Text(context.tr('GAME / SET CONTROL'),
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                letterSpacing: 0.6)),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              'Set 1',
              'Set 2',
              'Set 3',
              'Decider Set',
              'Match Completed'
            ].map((set) {
              final isSel = matchPeriod == set;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text(set,
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight:
                              isSel ? FontWeight.bold : FontWeight.normal)),
                  selected: isSel,
                  onSelected: (val) {
                    if (val) onPeriodChanged(set);
                  },
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),
        Text(context.tr('POINTS & ACTIONS ({activeTeamName})', {'activeTeamName': '$activeTeamName'}),
            style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                letterSpacing: 0.6)),
        const SizedBox(height: 10),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          childAspectRatio: 2.8,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          children: [
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'SCORE', eventValue: 1),
              icon: const Icon(Icons.add_circle_outline, size: 18),
              label: Text(context.tr('+1 Point'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber[800],
                  foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'ACE', eventValue: 1),
              icon: const Icon(Icons.flash_on_rounded, size: 18),
              label: Text(context.tr('⚡ Service Ace (+1)'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'SET_WON', eventValue: 1),
              icon: const Icon(Icons.emoji_events_rounded, size: 18),
              label: Text(context.tr('🏆 Set Won'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[700],
                  foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'FAULT', eventValue: 0),
              icon: const Icon(Icons.block_rounded, size: 18),
              label: Text(context.tr('❌ Fault / Out'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                onPressed: () =>
                    onSendScoringEvent(eventType: 'DEDUCT', eventValue: 1),
                icon: const Icon(Icons.remove_circle_outline, size: 16),
                label: Text(context.tr('-1 Point'), style: TextStyle(fontSize: 11)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onUndoLastEvent,
                icon: const Icon(Icons.undo, size: 16),
                label: Text(context.tr('Undo Last Point'),
                    style: TextStyle(fontSize: 11)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class KabaddiScoringPanel extends StatelessWidget {
  final bool isOrganizer;
  final bool isHomeTeamSelected;
  final String homeTeamName;
  final String awayTeamName;
  final String homeTeamId;
  final String awayTeamId;
  final List<Map<String, dynamic>> registeredPlayers;
  final String? selectedScorerId;
  final String matchPeriod;
  final ValueChanged<bool> onTeamSelected;
  final ValueChanged<String> onPeriodChanged;
  final ValueChanged<String> onScorerChanged;
  final void Function({required String eventType, required int eventValue})
      onSendScoringEvent;
  final VoidCallback onUndoLastEvent;

  const KabaddiScoringPanel({
    super.key,
    required this.isOrganizer,
    required this.isHomeTeamSelected,
    required this.homeTeamName,
    required this.awayTeamName,
    required this.homeTeamId,
    required this.awayTeamId,
    required this.registeredPlayers,
    required this.selectedScorerId,
    required this.matchPeriod,
    required this.onTeamSelected,
    required this.onPeriodChanged,
    required this.onScorerChanged,
    required this.onSendScoringEvent,
    required this.onUndoLastEvent,
  });

  @override
  Widget build(BuildContext context) {
    final activeTeamName = isHomeTeamSelected ? homeTeamName : awayTeamName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.tr('ACTIVE RAIDING TEAM'),
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                letterSpacing: 0.6)),
        const SizedBox(height: 8),
        ActiveTeamSelector(
          isHomeTeamSelected: isHomeTeamSelected,
          homeTeamName: homeTeamName,
          awayTeamName: awayTeamName,
          onTeamSelected: onTeamSelected,
        ),
        const SizedBox(height: 12),
        ActivePlayerScorerSelector(
          isHomeTeamSelected: isHomeTeamSelected,
          homeTeamId: homeTeamId,
          awayTeamId: awayTeamId,
          registeredPlayers: registeredPlayers,
          selectedScorerId: selectedScorerId,
          onScorerChanged: onScorerChanged,
        ),
        const SizedBox(height: 8),
        Text(context.tr('MATCH HALF'),
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                letterSpacing: 0.6)),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children:
                ['1st Half', 'Halftime', '2nd Half', 'Full Time'].map((half) {
              final isSel = matchPeriod == half;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text(half,
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight:
                              isSel ? FontWeight.bold : FontWeight.normal)),
                  selected: isSel,
                  onSelected: (val) {
                    if (val) onPeriodChanged(half);
                  },
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),
        Text(context.tr('KABADDI ACTIONS ({activeTeamName})', {'activeTeamName': '$activeTeamName'}),
            style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                letterSpacing: 0.6)),
        const SizedBox(height: 10),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          childAspectRatio: 2.8,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          children: [
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'SCORE', eventValue: 1),
              icon: const Icon(Icons.touch_app_rounded, size: 18),
              label: Text(context.tr('Touch Point (+1)'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal, foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'SCORE', eventValue: 1),
              icon: const Icon(Icons.star_rounded, size: 18),
              label: Text(context.tr('Bonus Point (+1)'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrange,
                  foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'SCORE', eventValue: 3),
              icon: const Icon(Icons.bolt_rounded, size: 18),
              label: Text(context.tr('⚡ Super Raid (+3)'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'SCORE', eventValue: 1),
              icon: const Icon(Icons.shield_rounded, size: 18),
              label: Text(context.tr('Tackle Point (+1)'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'SCORE', eventValue: 2),
              icon: const Icon(Icons.security_rounded, size: 18),
              label: Text(context.tr('Super Tackle (+2)'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[700],
                  foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'SCORE', eventValue: 2),
              icon: const Icon(Icons.people_alt_rounded, size: 18),
              label: Text(context.tr('All-Out (+2)'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                onPressed: () =>
                    onSendScoringEvent(eventType: 'DEDUCT', eventValue: 1),
                icon: const Icon(Icons.remove_circle_outline, size: 16),
                label: Text(context.tr('-1 Pt'), style: TextStyle(fontSize: 11)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onUndoLastEvent,
                icon: const Icon(Icons.undo, size: 16),
                label: Text(context.tr('Undo Last Raid/Tackle'),
                    style: TextStyle(fontSize: 11)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class GeneralScoringPanel extends StatelessWidget {
  final bool isOrganizer;
  final bool isHomeTeamSelected;
  final String homeTeamName;
  final String awayTeamName;
  final String homeTeamId;
  final String awayTeamId;
  final List<Map<String, dynamic>> registeredPlayers;
  final String? selectedScorerId;
  final ValueChanged<bool> onTeamSelected;
  final ValueChanged<String> onScorerChanged;
  final void Function({required String eventType, required int eventValue})
      onSendScoringEvent;
  final VoidCallback onUndoLastEvent;

  const GeneralScoringPanel({
    super.key,
    required this.isOrganizer,
    required this.isHomeTeamSelected,
    required this.homeTeamName,
    required this.awayTeamName,
    required this.homeTeamId,
    required this.awayTeamId,
    required this.registeredPlayers,
    required this.selectedScorerId,
    required this.onTeamSelected,
    required this.onScorerChanged,
    required this.onSendScoringEvent,
    required this.onUndoLastEvent,
  });

  @override
  Widget build(BuildContext context) {
    final activeTeamName = isHomeTeamSelected ? homeTeamName : awayTeamName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.tr('ACTIVE TEAM FOR SCORING'),
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                letterSpacing: 0.6)),
        const SizedBox(height: 8),
        ActiveTeamSelector(
          isHomeTeamSelected: isHomeTeamSelected,
          homeTeamName: homeTeamName,
          awayTeamName: awayTeamName,
          onTeamSelected: onTeamSelected,
        ),
        const SizedBox(height: 12),
        ActivePlayerScorerSelector(
          isHomeTeamSelected: isHomeTeamSelected,
          homeTeamId: homeTeamId,
          awayTeamId: awayTeamId,
          registeredPlayers: registeredPlayers,
          selectedScorerId: selectedScorerId,
          onScorerChanged: onScorerChanged,
        ),
        const SizedBox(height: 8),
        Text(context.tr('SCORE POINTS ({activeTeamName})', {'activeTeamName': '$activeTeamName'}),
            style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                letterSpacing: 0.6)),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () =>
                    onSendScoringEvent(eventType: 'SCORE', eventValue: 1),
                child: Text(context.tr('+1 Point'),
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () =>
                    onSendScoringEvent(eventType: 'SCORE', eventValue: 2),
                child: Text(context.tr('+2 Points'),
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () =>
                    onSendScoringEvent(eventType: 'SCORE', eventValue: 3),
                child: Text(context.tr('+3 Points'),
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber[800],
                    foregroundColor: Colors.white),
                onPressed: () =>
                    onSendScoringEvent(eventType: 'FOUL', eventValue: 0),
                icon: const Icon(Icons.warning_amber_rounded, size: 16),
                label: Text(context.tr('Foul / Warning'),
                    style: TextStyle(fontSize: 11)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                onPressed: () =>
                    onSendScoringEvent(eventType: 'DEDUCT', eventValue: 1),
                icon: const Icon(Icons.remove_circle_outline, size: 16),
                label: Text(context.tr('-1 Point'), style: TextStyle(fontSize: 11)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: onUndoLastEvent,
            icon: const Icon(Icons.undo, size: 16),
            label: Text(context.tr('Undo Last Score Event'),
                style: TextStyle(fontSize: 12)),
          ),
        ),
      ],
    );
  }
}

// ==========================================
// 7. HOCKEY SCORING PANEL (Field / Turf Hockey)
// ==========================================
class HockeyScoringPanel extends StatelessWidget {
  final bool isOrganizer;
  final bool isHomeTeamSelected;
  final String homeTeamName;
  final String awayTeamName;
  final String homeTeamId;
  final String awayTeamId;
  final List<Map<String, dynamic>> registeredPlayers;
  final String? selectedScorerId;
  final String matchPeriod;
  final ValueChanged<bool> onTeamSelected;
  final ValueChanged<String> onPeriodChanged;
  final ValueChanged<String> onScorerChanged;
  final void Function({
    required String eventType,
    required int eventValue,
  }) onSendScoringEvent;
  final VoidCallback onUndoLastEvent;

  const HockeyScoringPanel({
    super.key,
    required this.isOrganizer,
    required this.isHomeTeamSelected,
    required this.homeTeamName,
    required this.awayTeamName,
    required this.homeTeamId,
    required this.awayTeamId,
    required this.registeredPlayers,
    required this.selectedScorerId,
    required this.matchPeriod,
    required this.onTeamSelected,
    required this.onPeriodChanged,
    required this.onScorerChanged,
    required this.onSendScoringEvent,
    required this.onUndoLastEvent,
  });

  @override
  Widget build(BuildContext context) {
    final activeTeamName = isHomeTeamSelected ? homeTeamName : awayTeamName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.tr('ACTIVE TEAM FOR SCORING'),
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                letterSpacing: 0.6)),
        const SizedBox(height: 8),
        ActiveTeamSelector(
          isHomeTeamSelected: isHomeTeamSelected,
          homeTeamName: homeTeamName,
          awayTeamName: awayTeamName,
          onTeamSelected: onTeamSelected,
        ),
        const SizedBox(height: 12),
        ActivePlayerScorerSelector(
          isHomeTeamSelected: isHomeTeamSelected,
          homeTeamId: homeTeamId,
          awayTeamId: awayTeamId,
          registeredPlayers: registeredPlayers,
          selectedScorerId: selectedScorerId,
          onScorerChanged: onScorerChanged,
        ),
        const SizedBox(height: 8),
        Text(context.tr('HOCKEY QUARTER / PERIOD'),
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                letterSpacing: 0.6)),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              'Q1 (15m)',
              'Q2 (15m)',
              'Halftime',
              'Q3 (15m)',
              'Q4 (15m)',
              'Shootout',
              'Full Time'
            ].map((quarter) {
              final isSel = matchPeriod == quarter;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text(quarter,
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight:
                              isSel ? FontWeight.bold : FontWeight.normal)),
                  selected: isSel,
                  onSelected: (val) {
                    if (val) onPeriodChanged(quarter);
                  },
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),
        Text(context.tr('HOCKEY ACTIONS ({activeTeamName})', {'activeTeamName': '$activeTeamName'}),
            style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                letterSpacing: 0.6)),
        const SizedBox(height: 10),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          childAspectRatio: 2.8,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          children: [
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'FIELD_GOAL', eventValue: 1),
              icon: const Icon(Icons.sports_hockey_rounded, size: 18),
              label: Text(context.tr('🏑 Field Goal (+1)'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal, foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'PENALTY_CORNER_GOAL', eventValue: 1),
              icon: const Icon(Icons.flag_rounded, size: 18),
              label: Text(context.tr('🎯 PC Goal (+1)'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo, foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'PENALTY_STROKE', eventValue: 1),
              icon: const Icon(Icons.gps_fixed_rounded, size: 18),
              label: Text(context.tr('⚡ Penalty Stroke (+1)'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueGrey, foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'PENALTY_CORNER_EARNED', eventValue: 0),
              icon: const Icon(Icons.outlined_flag_rounded, size: 18),
              label: Text(context.tr('🚩 PC Earned'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade800,
                  foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'GREEN_CARD', eventValue: 0),
              icon: const Icon(Icons.style_rounded, size: 18),
              label: Text(context.tr('🟩 Green Card (2m)'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber.shade800,
                  foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'YELLOW_CARD', eventValue: 0),
              icon: const Icon(Icons.style_rounded, size: 18),
              label: Text(context.tr('🟨 Yellow Card (5m)'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade700,
                  foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'RED_CARD', eventValue: 0),
              icon: const Icon(Icons.style_rounded, size: 18),
              label: Text(context.tr('🟥 Red Card'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'SHOOTOUT_GOAL', eventValue: 1),
              icon: const Icon(Icons.sports_score_rounded, size: 18),
              label: Text(context.tr('🏆 Shootout Goal (+1)'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                onPressed: () =>
                    onSendScoringEvent(eventType: 'DEDUCT', eventValue: 1),
                icon: const Icon(Icons.remove_circle_outline, size: 16),
                label: Text(context.tr('-1 Goal (Deduct)'),
                    style: TextStyle(fontSize: 11)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onUndoLastEvent,
                icon: const Icon(Icons.undo, size: 16),
                label: Text(context.tr('Undo Last Event'),
                    style: TextStyle(fontSize: 11)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ==========================================
// 8. VOLLEYBALL SCORING PANEL
// ==========================================
class VolleyballScoringPanel extends StatelessWidget {
  final bool isOrganizer;
  final bool isHomeTeamSelected;
  final String homeTeamName;
  final String awayTeamName;
  final String homeTeamId;
  final String awayTeamId;
  final List<Map<String, dynamic>> registeredPlayers;
  final String? selectedScorerId;
  final String matchPeriod;
  final ValueChanged<bool> onTeamSelected;
  final ValueChanged<String> onPeriodChanged;
  final ValueChanged<String> onScorerChanged;
  final void Function({
    required String eventType,
    required int eventValue,
  }) onSendScoringEvent;
  final VoidCallback onUndoLastEvent;

  const VolleyballScoringPanel({
    super.key,
    required this.isOrganizer,
    required this.isHomeTeamSelected,
    required this.homeTeamName,
    required this.awayTeamName,
    required this.homeTeamId,
    required this.awayTeamId,
    required this.registeredPlayers,
    required this.selectedScorerId,
    required this.matchPeriod,
    required this.onTeamSelected,
    required this.onPeriodChanged,
    required this.onScorerChanged,
    required this.onSendScoringEvent,
    required this.onUndoLastEvent,
  });

  @override
  Widget build(BuildContext context) {
    final activeTeamName = isHomeTeamSelected ? homeTeamName : awayTeamName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.tr('ACTIVE TEAM FOR SCORING'),
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                letterSpacing: 0.6)),
        const SizedBox(height: 8),
        ActiveTeamSelector(
          isHomeTeamSelected: isHomeTeamSelected,
          homeTeamName: homeTeamName,
          awayTeamName: awayTeamName,
          onTeamSelected: onTeamSelected,
        ),
        const SizedBox(height: 12),
        ActivePlayerScorerSelector(
          isHomeTeamSelected: isHomeTeamSelected,
          homeTeamId: homeTeamId,
          awayTeamId: awayTeamId,
          registeredPlayers: registeredPlayers,
          selectedScorerId: selectedScorerId,
          onScorerChanged: onScorerChanged,
        ),
        const SizedBox(height: 8),
        Text(context.tr('VOLLEYBALL SET CONTROL'),
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                letterSpacing: 0.6)),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              'Set 1 (25pts)',
              'Set 2 (25pts)',
              'Set 3 (25pts)',
              'Set 4 (25pts)',
              'Decider Set (15pts)',
              'Match Finished'
            ].map((set) {
              final isSel = matchPeriod == set;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text(set,
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight:
                              isSel ? FontWeight.bold : FontWeight.normal)),
                  selected: isSel,
                  onSelected: (val) {
                    if (val) onPeriodChanged(set);
                  },
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),
        Text(context.tr('VOLLEYBALL ACTIONS ({activeTeamName})', {'activeTeamName': '$activeTeamName'}),
            style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                letterSpacing: 0.6)),
        const SizedBox(height: 10),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          childAspectRatio: 2.8,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          children: [
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'SPIKE_KILL', eventValue: 1),
              icon: const Icon(Icons.flash_on_rounded, size: 18),
              label: Text(context.tr('🏐 Spike / Kill (+1)'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal, foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'BLOCK_POINT', eventValue: 1),
              icon: const Icon(Icons.shield_rounded, size: 18),
              label: Text(context.tr('🛑 Block (+1)'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber.shade800,
                  foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'ACE', eventValue: 1),
              icon: const Icon(Icons.sports_volleyball_rounded, size: 18),
              label: Text(context.tr('⚡ Service Ace (+1)'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'SET_WON', eventValue: 1),
              icon: const Icon(Icons.emoji_events_rounded, size: 18),
              label: Text(context.tr('🏆 Set Won'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade700,
                  foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'FAULT', eventValue: 0),
              icon: const Icon(Icons.block_rounded, size: 18),
              label: Text(context.tr('❌ Net / Service Fault'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueGrey, foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'TIMEOUT', eventValue: 0),
              icon: const Icon(Icons.timer_outlined, size: 18),
              label: Text(context.tr('⏱️ Timeout Called'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                onPressed: () =>
                    onSendScoringEvent(eventType: 'DEDUCT', eventValue: 1),
                icon: const Icon(Icons.remove_circle_outline, size: 16),
                label: Text(context.tr('-1 Point'), style: TextStyle(fontSize: 11)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onUndoLastEvent,
                icon: const Icon(Icons.undo, size: 16),
                label: Text(context.tr('Undo Last Event'),
                    style: TextStyle(fontSize: 11)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ==========================================
// 9. TABLE TENNIS SCORING PANEL (Ping Pong)
// ==========================================
class TableTennisScoringPanel extends StatelessWidget {
  final bool isOrganizer;
  final bool isHomeTeamSelected;
  final String homeTeamName;
  final String awayTeamName;
  final String homeTeamId;
  final String awayTeamId;
  final List<Map<String, dynamic>> registeredPlayers;
  final String? selectedScorerId;
  final String matchPeriod;
  final ValueChanged<bool> onTeamSelected;
  final ValueChanged<String> onPeriodChanged;
  final ValueChanged<String> onScorerChanged;
  final void Function({
    required String eventType,
    required int eventValue,
  }) onSendScoringEvent;
  final VoidCallback onUndoLastEvent;

  const TableTennisScoringPanel({
    super.key,
    required this.isOrganizer,
    required this.isHomeTeamSelected,
    required this.homeTeamName,
    required this.awayTeamName,
    required this.homeTeamId,
    required this.awayTeamId,
    required this.registeredPlayers,
    required this.selectedScorerId,
    required this.matchPeriod,
    required this.onTeamSelected,
    required this.onPeriodChanged,
    required this.onScorerChanged,
    required this.onSendScoringEvent,
    required this.onUndoLastEvent,
  });

  @override
  Widget build(BuildContext context) {
    final activeTeamName = isHomeTeamSelected ? homeTeamName : awayTeamName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.tr('ACTIVE PLAYER / TEAM FOR SCORING'),
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                letterSpacing: 0.6)),
        const SizedBox(height: 8),
        ActiveTeamSelector(
          isHomeTeamSelected: isHomeTeamSelected,
          homeTeamName: homeTeamName,
          awayTeamName: awayTeamName,
          onTeamSelected: onTeamSelected,
        ),
        const SizedBox(height: 12),
        ActivePlayerScorerSelector(
          isHomeTeamSelected: isHomeTeamSelected,
          homeTeamId: homeTeamId,
          awayTeamId: awayTeamId,
          registeredPlayers: registeredPlayers,
          selectedScorerId: selectedScorerId,
          onScorerChanged: onScorerChanged,
        ),
        const SizedBox(height: 8),
        Text(context.tr('TABLE TENNIS GAME CONTROL (11 PTS)'),
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                letterSpacing: 0.6)),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              'Game 1',
              'Game 2',
              'Game 3',
              'Game 4',
              'Game 5',
              'Game 6',
              'Game 7',
              'Match Finished'
            ].map((game) {
              final isSel = matchPeriod == game;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text(context.tr(game),
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight:
                              isSel ? FontWeight.bold : FontWeight.normal)),
                  selected: isSel,
                  onSelected: (val) {
                    if (val) onPeriodChanged(game);
                  },
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),
        Text(context.tr('TABLE TENNIS ACTIONS ({activeTeamName})', {'activeTeamName': '$activeTeamName'}),
            style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                letterSpacing: 0.6)),
        const SizedBox(height: 10),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          childAspectRatio: 2.8,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          children: [
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'SCORE', eventValue: 1),
              icon: const Icon(Icons.add_circle_outline, size: 18),
              label: Text(context.tr('🏓 Point Won (+1)'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber.shade800,
                  foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'ACE', eventValue: 1),
              icon: const Icon(Icons.flash_on_rounded, size: 18),
              label: Text(context.tr('⚡ Service Ace (+1)'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal, foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'EDGE_BALL', eventValue: 1),
              icon: const Icon(Icons.sports_tennis_rounded, size: 18),
              label: Text(context.tr('🔀 Edge / Net In (+1)'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'GAME_WON', eventValue: 1),
              icon: const Icon(Icons.emoji_events_rounded, size: 18),
              label: Text(context.tr('🏆 Game Won'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade700,
                  foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'FAULT', eventValue: 0),
              icon: const Icon(Icons.close_rounded, size: 18),
              label: Text(context.tr('❌ Unforced Error'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueGrey, foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'TIMEOUT', eventValue: 0),
              icon: const Icon(Icons.timer_outlined, size: 18),
              label: Text(context.tr('⏱️ Timeout (1 min)'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                onPressed: () =>
                    onSendScoringEvent(eventType: 'DEDUCT', eventValue: 1),
                icon: const Icon(Icons.remove_circle_outline, size: 16),
                label: Text(context.tr('-1 Point'), style: TextStyle(fontSize: 11)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onUndoLastEvent,
                icon: const Icon(Icons.undo, size: 16),
                label: Text(context.tr('Undo Last Event'),
                    style: TextStyle(fontSize: 11)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ==========================================
// 10. COMBAT SPORTS SCORING PANEL (Boxing / MMA / Karate / Taekwondo / Wrestling)
// ==========================================
class CombatSportsScoringPanel extends StatelessWidget {
  final bool isOrganizer;
  final bool isHomeTeamSelected;
  final String homeTeamName;
  final String awayTeamName;
  final String homeTeamId;
  final String awayTeamId;
  final List<Map<String, dynamic>> registeredPlayers;
  final String? selectedScorerId;
  final String matchPeriod;
  final ValueChanged<bool> onTeamSelected;
  final ValueChanged<String> onPeriodChanged;
  final ValueChanged<String> onScorerChanged;
  final void Function({
    required String eventType,
    required int eventValue,
  }) onSendScoringEvent;
  final VoidCallback onUndoLastEvent;

  const CombatSportsScoringPanel({
    super.key,
    required this.isOrganizer,
    required this.isHomeTeamSelected,
    required this.homeTeamName,
    required this.awayTeamName,
    required this.homeTeamId,
    required this.awayTeamId,
    required this.registeredPlayers,
    required this.selectedScorerId,
    required this.matchPeriod,
    required this.onTeamSelected,
    required this.onPeriodChanged,
    required this.onScorerChanged,
    required this.onSendScoringEvent,
    required this.onUndoLastEvent,
  });

  @override
  Widget build(BuildContext context) {
    final activeTeamName = isHomeTeamSelected ? homeTeamName : awayTeamName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.tr('ACTIVE FIGHTER / CORNER'),
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                letterSpacing: 0.6)),
        const SizedBox(height: 8),
        ActiveTeamSelector(
          isHomeTeamSelected: isHomeTeamSelected,
          homeTeamName: homeTeamName,
          awayTeamName: awayTeamName,
          onTeamSelected: onTeamSelected,
        ),
        const SizedBox(height: 12),
        ActivePlayerScorerSelector(
          isHomeTeamSelected: isHomeTeamSelected,
          homeTeamId: homeTeamId,
          awayTeamId: awayTeamId,
          registeredPlayers: registeredPlayers,
          selectedScorerId: selectedScorerId,
          onScorerChanged: onScorerChanged,
        ),
        const SizedBox(height: 8),
        Text(context.tr('ROUND CONTROL'),
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                letterSpacing: 0.6)),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              'Round 1',
              'Round 2',
              'Round 3',
              'Round 4',
              'Round 5',
              'Bout Ended'
            ].map((round) {
              final isSel = matchPeriod == round;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text(round,
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight:
                              isSel ? FontWeight.bold : FontWeight.normal)),
                  selected: isSel,
                  onSelected: (val) {
                    if (val) onPeriodChanged(round);
                  },
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),
        Text(context.tr('COMBAT ACTIONS ({activeTeamName})', {'activeTeamName': '$activeTeamName'}),
            style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                letterSpacing: 0.6)),
        const SizedBox(height: 10),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          childAspectRatio: 2.8,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          children: [
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'STRIKE', eventValue: 1),
              icon: const Icon(Icons.sports_mma_rounded, size: 18),
              label: Text(context.tr('🥊 Strike / Punch (+1)'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo, foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'KICK_STRIKE', eventValue: 2),
              icon: const Icon(Icons.sports_kabaddi_rounded, size: 18),
              label: Text(context.tr('🥋 Head Kick / High (+2)'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal, foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'TAKEDOWN', eventValue: 2),
              icon: const Icon(Icons.fitness_center_rounded, size: 18),
              label: Text(context.tr('🤼 Takedown (+2)'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'REVERSAL', eventValue: 1),
              icon: const Icon(Icons.sync_rounded, size: 18),
              label: Text(context.tr('🔄 Escape / Reversal (+1)'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange.shade800,
                  foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'KNOCKDOWN', eventValue: 1),
              icon: const Icon(Icons.offline_bolt_rounded, size: 18),
              label: Text(context.tr('💥 Knockdown (+1)'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade700,
                  foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'DEDUCT', eventValue: 1),
              icon: const Icon(Icons.warning_amber_rounded, size: 18),
              label: Text(context.tr('⚠️ Warning / Penalty (-1)'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                onPressed: () =>
                    onSendScoringEvent(eventType: 'DEDUCT', eventValue: 1),
                icon: const Icon(Icons.remove_circle_outline, size: 16),
                label: Text(context.tr('-1 Point'), style: TextStyle(fontSize: 11)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onUndoLastEvent,
                icon: const Icon(Icons.undo, size: 16),
                label: Text(context.tr('Undo Last Event'),
                    style: TextStyle(fontSize: 11)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ==========================================
// 11. ESPORTS SCORING PANEL (BGMI, Valorant, Free Fire, CS, FIFA)
// ==========================================
class EsportsScoringPanel extends StatelessWidget {
  final bool isOrganizer;
  final bool isHomeTeamSelected;
  final String homeTeamName;
  final String awayTeamName;
  final String homeTeamId;
  final String awayTeamId;
  final List<Map<String, dynamic>> registeredPlayers;
  final String? selectedScorerId;
  final String matchPeriod;
  final ValueChanged<bool> onTeamSelected;
  final ValueChanged<String> onPeriodChanged;
  final ValueChanged<String> onScorerChanged;
  final void Function({
    required String eventType,
    required int eventValue,
  }) onSendScoringEvent;
  final VoidCallback onUndoLastEvent;

  const EsportsScoringPanel({
    super.key,
    required this.isOrganizer,
    required this.isHomeTeamSelected,
    required this.homeTeamName,
    required this.awayTeamName,
    required this.homeTeamId,
    required this.awayTeamId,
    required this.registeredPlayers,
    required this.selectedScorerId,
    required this.matchPeriod,
    required this.onTeamSelected,
    required this.onPeriodChanged,
    required this.onScorerChanged,
    required this.onSendScoringEvent,
    required this.onUndoLastEvent,
  });

  @override
  Widget build(BuildContext context) {
    final activeTeamName = isHomeTeamSelected ? homeTeamName : awayTeamName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.tr('ACTIVE TEAM / CLAN FOR SCORING'),
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                letterSpacing: 0.6)),
        const SizedBox(height: 8),
        ActiveTeamSelector(
          isHomeTeamSelected: isHomeTeamSelected,
          homeTeamName: homeTeamName,
          awayTeamName: awayTeamName,
          onTeamSelected: onTeamSelected,
        ),
        const SizedBox(height: 12),
        ActivePlayerScorerSelector(
          isHomeTeamSelected: isHomeTeamSelected,
          homeTeamId: homeTeamId,
          awayTeamId: awayTeamId,
          registeredPlayers: registeredPlayers,
          selectedScorerId: selectedScorerId,
          onScorerChanged: onScorerChanged,
        ),
        const SizedBox(height: 8),
        Text(context.tr('MAP / ROUND CONTROL'),
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                letterSpacing: 0.6)),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              'Map 1',
              'Map 2',
              'Map 3',
              'Decider Map',
              'Match Completed'
            ].map((map) {
              final isSel = matchPeriod == map;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text(map,
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight:
                              isSel ? FontWeight.bold : FontWeight.normal)),
                  selected: isSel,
                  onSelected: (val) {
                    if (val) onPeriodChanged(map);
                  },
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),
        Text(context.tr('ESPORTS ACTIONS ({activeTeamName})', {'activeTeamName': '$activeTeamName'}),
            style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                letterSpacing: 0.6)),
        const SizedBox(height: 10),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          childAspectRatio: 2.8,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          children: [
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'ROUND_WON', eventValue: 1),
              icon: const Icon(Icons.emoji_events_rounded, size: 18),
              label: Text(context.tr('🎯 Round Won (+1)'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade700,
                  foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'KILL_FRAG', eventValue: 1),
              icon: const Icon(Icons.gps_fixed_rounded, size: 18),
              label: Text(context.tr('💀 Kill / Frag (+1)'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal, foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'OBJECTIVE', eventValue: 1),
              icon: const Icon(Icons.flag_rounded, size: 18),
              label: Text(context.tr('💣 Spike / Defuse (+1)'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber.shade800,
                  foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'PLACEMENT_POINT', eventValue: 1),
              icon: const Icon(Icons.military_tech_rounded, size: 18),
              label: Text(context.tr('👑 Placement Pt (+1)'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'MAP_WON', eventValue: 1),
              icon: const Icon(Icons.stars_rounded, size: 18),
              label: Text(context.tr('🏆 Map Won'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueGrey, foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'TIMEOUT', eventValue: 0),
              icon: const Icon(Icons.pause_circle_outline, size: 18),
              label: Text(context.tr('⏱️ Tactical Timeout'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                onPressed: () =>
                    onSendScoringEvent(eventType: 'DEDUCT', eventValue: 1),
                icon: const Icon(Icons.remove_circle_outline, size: 16),
                label: Text(context.tr('-1 Point'), style: TextStyle(fontSize: 11)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onUndoLastEvent,
                icon: const Icon(Icons.undo, size: 16),
                label: Text(context.tr('Undo Last Event'),
                    style: TextStyle(fontSize: 11)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
