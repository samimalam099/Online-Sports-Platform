import 'package:flutter/material.dart';
import '../../../../../app/theme/app_colors.dart';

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
        const Text(
          'ATTRIBUTED PLAYER (SELECT WHO SCORED / ACTED)',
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
                return DropdownMenuItem<String>(
                  value: p['id']?.toString(),
                  child: Row(
                    children: [
                      const Icon(Icons.person_outline_rounded,
                          size: 16, color: AppColors.primary),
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
        const Text('ACTIVE TEAM FOR SCORING',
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
        const Text('MATCH PERIOD',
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
        Text('MATCH ACTIONS ($activeTeamName)',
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
              label: const Text('⚽ Goal (+1)',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal, foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'PENALTY', eventValue: 1),
              icon: const Icon(Icons.gps_fixed_rounded, size: 18),
              label: const Text('🎯 Penalty (+1)',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber[800],
                  foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'YELLOW_CARD', eventValue: 0),
              icon: const Icon(Icons.style_rounded, size: 18),
              label: const Text('🟨 Yellow Card',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[700],
                  foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'RED_CARD', eventValue: 0),
              icon: const Icon(Icons.style_rounded, size: 18),
              label: const Text('🟥 Red Card',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'OWN_GOAL', eventValue: 1),
              icon: const Icon(Icons.undo_rounded, size: 18),
              label: const Text('↩️ Own Goal',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueGrey,
                  foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'CORNER', eventValue: 0),
              icon: const Icon(Icons.flag_rounded, size: 18),
              label: const Text('🚩 Corner Kick',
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
                label: const Text('-1 Goal (Deduct)',
                    style: TextStyle(fontSize: 11)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onUndoLastEvent,
                icon: const Icon(Icons.undo, size: 16),
                label: const Text('Undo Last Event',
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
        const Text('ACTIVE TEAM FOR SCORING',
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
        const Text('QUARTER / PERIOD',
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
        Text('BASKETBALL POINTS ($activeTeamName)',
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
                child: const Column(
                  children: [
                    Text('+1',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                    Text('Free Throw', style: TextStyle(fontSize: 10)),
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
                child: const Column(
                  children: [
                    Text('+2',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                    Text('Field Goal', style: TextStyle(fontSize: 10)),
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
                child: const Column(
                  children: [
                    Text('+3',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                    Text('3-Pointer', style: TextStyle(fontSize: 10)),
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
                label: const Text('Team Foul', style: TextStyle(fontSize: 11)),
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
                label: const Text('Timeout', style: TextStyle(fontSize: 11)),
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
                label: const Text('-1 Pt', style: TextStyle(fontSize: 11)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onUndoLastEvent,
                icon: const Icon(Icons.undo, size: 16),
                label: const Text('Undo Last Event',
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
        const Text('ACTIVE PLAYER / TEAM FOR SCORING',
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
        const Text('GAME / SET CONTROL',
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
        Text('POINTS & ACTIONS ($activeTeamName)',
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
              label: const Text('+1 Point',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber[800],
                  foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'ACE', eventValue: 1),
              icon: const Icon(Icons.flash_on_rounded, size: 18),
              label: const Text('⚡ Service Ace (+1)',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'SET_WON', eventValue: 1),
              icon: const Icon(Icons.emoji_events_rounded, size: 18),
              label: const Text('🏆 Set Won',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[700],
                  foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'FAULT', eventValue: 0),
              icon: const Icon(Icons.block_rounded, size: 18),
              label: const Text('❌ Fault / Out',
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
                label: const Text('-1 Point', style: TextStyle(fontSize: 11)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onUndoLastEvent,
                icon: const Icon(Icons.undo, size: 16),
                label: const Text('Undo Last Point',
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
        const Text('ACTIVE RAIDING TEAM',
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
        const Text('MATCH HALF',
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
        Text('KABADDI ACTIONS ($activeTeamName)',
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
              label: const Text('Touch Point (+1)',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal, foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'SCORE', eventValue: 1),
              icon: const Icon(Icons.star_rounded, size: 18),
              label: const Text('Bonus Point (+1)',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrange,
                  foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'SCORE', eventValue: 3),
              icon: const Icon(Icons.bolt_rounded, size: 18),
              label: const Text('⚡ Super Raid (+3)',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'SCORE', eventValue: 1),
              icon: const Icon(Icons.shield_rounded, size: 18),
              label: const Text('Tackle Point (+1)',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'SCORE', eventValue: 2),
              icon: const Icon(Icons.security_rounded, size: 18),
              label: const Text('Super Tackle (+2)',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[700],
                  foregroundColor: Colors.white),
              onPressed: () =>
                  onSendScoringEvent(eventType: 'SCORE', eventValue: 2),
              icon: const Icon(Icons.people_alt_rounded, size: 18),
              label: const Text('All-Out (+2)',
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
                label: const Text('-1 Pt', style: TextStyle(fontSize: 11)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onUndoLastEvent,
                icon: const Icon(Icons.undo, size: 16),
                label: const Text('Undo Last Raid/Tackle',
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
        const Text('ACTIVE TEAM FOR SCORING',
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
        Text('SCORE POINTS ($activeTeamName)',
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
                child: const Text('+1 Point',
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
                child: const Text('+2 Points',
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
                child: const Text('+3 Points',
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
                label: const Text('Foul / Warning',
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
                label: const Text('-1 Point', style: TextStyle(fontSize: 11)),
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
            label: const Text('Undo Last Score Event',
                style: TextStyle(fontSize: 12)),
          ),
        ),
      ],
    );
  }
}
