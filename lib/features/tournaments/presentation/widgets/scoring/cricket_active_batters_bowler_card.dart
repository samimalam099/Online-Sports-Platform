import 'package:flutter/material.dart';
import '../../../../../app/theme/app_colors.dart';

import '../../../../../core/localization/app_localizations.dart';
class CricketBattingAndBowlerHeader extends StatelessWidget {
  final bool isOrganizer;
  final bool isFirstInnings;
  final String homeTeamName;
  final String awayTeamName;
  final String? activeBattingTeamName;
  final String? activeBowlingTeamName;
  final Map<String, dynamic>? bowler;
  final VoidCallback onToggleInnings;
  final VoidCallback onOpenSelectBowler;
  final VoidCallback? onChooseBattingBowling;

  const CricketBattingAndBowlerHeader({
    super.key,
    required this.isOrganizer,
    required this.isFirstInnings,
    required this.homeTeamName,
    required this.awayTeamName,
    this.activeBattingTeamName,
    this.activeBowlingTeamName,
    required this.bowler,
    required this.onToggleInnings,
    required this.onOpenSelectBowler,
    this.onChooseBattingBowling,
  });

  @override
  Widget build(BuildContext context) {
    final battingTeamName = activeBattingTeamName ?? (isFirstInnings ? homeTeamName : awayTeamName);
    final bowlingTeamName = activeBowlingTeamName ?? (isFirstInnings ? awayTeamName : homeTeamName);
    final bName = bowler?['name'] ?? 'Select Bowler';
    final bOvers = bowler?['overs'] ?? '0.0';
    final bRuns = bowler?['runs'] ?? 0;
    final bWkts = bowler?['wickets'] ?? 0;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left Column: CURRENT BATTING TEAM
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary.withAlpha(15),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.primary.withAlpha(45)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.sports_cricket_rounded,
                        color: AppColors.primary, size: 16),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        isFirstInnings
                            ? context.tr('1st Innings (Batting)')
                            : context.tr('2nd Innings (Batting)'),
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  battingTeamName,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 13.5),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  context.tr('Bowling: {bowlingTeamName}', {'bowlingTeamName': '$bowlingTeamName'}),
                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (isOrganizer) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      if (onChooseBattingBowling != null)
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 3),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            backgroundColor: AppColors.primary.withAlpha(20),
                          ),
                          onPressed: onChooseBattingBowling,
                          icon: const Icon(Icons.sports_cricket, size: 12, color: AppColors.primary),
                          label: Text(
                            context.tr('Choose Bat/Bowl'),
                            style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: AppColors.primary),
                          ),
                        ),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 3),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: onToggleInnings,
                        icon: const Icon(Icons.swap_horiz_rounded, size: 12),
                        label: Text(
                          context.tr('Switch Innings'),
                          style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        // Right Column: CURRENT BOWLER
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.orange.withAlpha(15),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.orange.withAlpha(50)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.sports_baseball_rounded,
                        color: Colors.deepOrange, size: 16),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        context.tr('Current Bowler'),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepOrange,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  bName,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 13.5),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  context.tr('{bOvers} ov • {bWkts} wkt / {bRuns} runs', {'bOvers': '$bOvers', 'bWkts': '$bWkts', 'bRuns': '$bRuns'}),
                  style: const TextStyle(
                    fontSize: 10,
                    color: Colors.deepOrange,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (isOrganizer) ...[
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: onOpenSelectBowler,
                    icon: const Icon(Icons.sports_baseball_outlined, size: 13),
                    label: Text(
                      context.tr('Change Bowler'),
                      style:
                          TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class CricketWicketFallenAlertBanner extends StatelessWidget {
  final bool isOrganizer;
  final Map<String, dynamic>? lastWicketInfo;
  final bool isStrikerVacant;
  final bool isNonStrikerVacant;
  final void Function(bool isStriker) onSelectNextBatter;

  const CricketWicketFallenAlertBanner({
    super.key,
    required this.isOrganizer,
    required this.lastWicketInfo,
    required this.isStrikerVacant,
    required this.isNonStrikerVacant,
    required this.onSelectNextBatter,
  });

  @override
  Widget build(BuildContext context) {
    final dismissedName = lastWicketInfo?['name'] ?? 'Batter';
    final wicketType = lastWicketInfo?['wicketType'] ?? 'Out';
    final bowlerName = lastWicketInfo?['bowler'] ?? '';

    if (!isStrikerVacant && !isNonStrikerVacant && lastWicketInfo == null) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.shade900.withAlpha(35),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.shade400, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.warning_rounded,
                    color: Colors.white, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr('🚨 WICKET HAS FALLEN! (विकेट गिर गया)'),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: Colors.redAccent,
                      ),
                    ),
                    if (lastWicketInfo != null)
                      Text(
                        '$dismissedName OUT ($wicketType${bowlerName.isNotEmpty ? " • b $bowlerName" : ""})',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 13.5),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (isOrganizer && (isStrikerVacant || isNonStrikerVacant)) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () => onSelectNextBatter(isStrikerVacant),
                icon: const Icon(Icons.person_add_alt_1_rounded, size: 16),
                label: Text(
                  isStrikerVacant
                      ? context.tr('CHOOSE NEXT STRIKER BATTER 🏏')
                      : context.tr('CHOOSE NEXT NON-STRIKER BATTER 🏏'),
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class CricketBatterCard extends StatelessWidget {
  final Map<String, dynamic>? batter;
  final bool isStriker;
  final bool isOrganizer;
  final VoidCallback? onTap;

  const CricketBatterCard({
    super.key,
    required this.batter,
    required this.isStriker,
    required this.isOrganizer,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (batter == null) {
      // WICKET FALLEN / VACANT BATTER SLOT - HIGHLIGHT CLEARLY IN RED!
      return Card(
        elevation: 2,
        color: Colors.red.withAlpha(20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Colors.red, width: 1.5),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: isOrganizer ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        isStriker ? context.tr('⭐ STRIKER OUT') : context.tr('NON-STRIKER OUT'),
                        style: const TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const Icon(Icons.warning_amber_rounded,
                        color: Colors.red, size: 16),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  context.tr('Wicket Fallen!'),
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: Colors.red),
                ),
                const SizedBox(height: 2),
                Text(
                  isOrganizer
                      ? context.tr('Tap to choose next batter')
                      : context.tr('Awaiting next batter'),
                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                ),
                if (isOrganizer) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.person_add_alt_1_rounded,
                            color: Colors.white, size: 13),
                        SizedBox(width: 4),
                        Text(
                          context.tr('Choose Batter'),
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 10.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }

    final name = batter!['name'] ??
        (isStriker ? 'Select Striker' : 'Select Non-Striker');
    final code = batter!['code'] ?? 'ID: PX-IND-XXXX';
    final runs = batter!['runs'] ?? 0;
    final balls = batter!['balls'] ?? 0;
    final fours = batter!['fours'] ?? 0;
    final sixes = batter!['sixes'] ?? 0;
    final sr = batter!['sr'] ?? 0.0;

    return Card(
      elevation: isStriker ? 2 : 0,
      color: isStriker ? AppColors.primary.withAlpha(12) : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isStriker ? AppColors.primary : Colors.grey.shade300,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: isOrganizer ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    isStriker ? context.tr('⭐ STRIKER') : context.tr('NON-STRIKER'),
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.bold,
                      color: isStriker ? AppColors.primary : Colors.grey,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                name,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                overflow: TextOverflow.ellipsis,
              ),
              Text(code,
                  style: const TextStyle(fontSize: 9.5, color: Colors.grey)),
              const SizedBox(height: 6),
              Text(
                context.tr('{runs} Runs ({balls} Balls)', {'runs': '$runs', 'balls': '$balls'}),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                  color: AppColors.primaryGreen,
                ),
              ),
              Text(
                context.tr('{fours} × 4  •  {sixes} × 6  •  SR: {sr}', {'fours': '$fours', 'sixes': '$sixes', 'sr': '$sr'}),
                style: const TextStyle(fontSize: 9.5, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CricketCurrentBattersSection extends StatelessWidget {
  final bool isOrganizer;
  final Map<String, dynamic>? striker;
  final Map<String, dynamic>? nonStriker;
  final VoidCallback onSwapStriker;
  final void Function(bool isStriker) onOpenSelectBatter;

  const CricketCurrentBattersSection({
    super.key,
    required this.isOrganizer,
    required this.striker,
    required this.nonStriker,
    required this.onSwapStriker,
    required this.onOpenSelectBatter,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr('CURRENT BATTERS'),
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
            letterSpacing: 0.6,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: CricketBatterCard(
                batter: striker,
                isStriker: true,
                isOrganizer: isOrganizer,
                onTap: () => onOpenSelectBatter(true),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: CricketBatterCard(
                batter: nonStriker,
                isStriker: false,
                isOrganizer: isOrganizer,
                onTap: () => onOpenSelectBatter(false),
              ),
            ),
          ],
        ),
        if (isOrganizer) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    onPressed: () => onOpenSelectBatter(true),
                    icon: const Icon(Icons.person_add_rounded, size: 14),
                    label: Text(
                      context.tr('Striker'),
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.clip,
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 40,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  onPressed: onSwapStriker,
                  child: Text(
                    context.tr('Swap ⇄'),
                    maxLines: 1,
                    softWrap: false,
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    onPressed: () => onOpenSelectBatter(false),
                    icon: const Icon(Icons.person_add_rounded, size: 14),
                    label: Text(
                      context.tr('Non-Striker'),
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.clip,
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
