part of '../pages/live_match_scoring_page.dart';

/// UI-only builders extracted from the live scoring page to keep its state and
/// scoring orchestration separate from presentation sections.
extension _LiveMatchScoringPageBuilders on _LiveMatchScoringPageState {
  Widget _buildHeaderDeskCard(bool isOrganizer) {
    final normSport = LiveMatchScoringUtils.normalizeSport(_sportName);
    final isCricket = normSport == 'Cricket';
    final isFootball = normSport == 'Football';
    final isBasketball = normSport == 'Basketball';
    final isBadmintonOrTennis = normSport == 'Badminton' || normSport == 'Tennis' || normSport == 'Volleyball' || normSport == 'Table Tennis';

    return Card(
      color: Colors.blue.shade900,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isOrganizer ? 'OFFICIAL PLAYXERA SCORING DESK' : 'LIVE MATCH SCORECARD',
                  style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Colors.amber, letterSpacing: 0.8),
                ),
                PopupMenuButton<String>(
                  onSelected: (val) {
                    setState(() {
                      _sportName = val;
                      _striker = null;
                      _nonStriker = null;
                      _bowler = null;
                      if (val == 'Cricket') {
                        _initializeActivePlayers();
                      }
                    });
                  },
                  color: const Color(0xFF1E293B),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(30),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.amber.withAlpha(90)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${LiveMatchScoringUtils.sportEmoji(_sportName)} $_sportName',
                          style: const TextStyle(color: Colors.amber, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.arrow_drop_down, color: Colors.amber, size: 16),
                      ],
                    ),
                  ),
                  itemBuilder: (ctx) => [
                    'Cricket',
                    'Football',
                    'Basketball',
                    'Badminton',
                    'Tennis',
                    'Volleyball',
                    'Kabaddi',
                    'General',
                  ].map((s) => PopupMenuItem(
                    value: s,
                    child: Text('${LiveMatchScoringUtils.sportEmoji(s)} $s', style: const TextStyle(color: Colors.white, fontSize: 12)),
                  )).toList(),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        _homeTeamName,
                        style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isCricket
                            ? '$_homeScore/$_homeWickets'
                            : '$_homeScore',
                        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      if (isCricket)
                        Text('($_homeOvers ov)', style: const TextStyle(fontSize: 11, color: Colors.white70))
                      else
                        Text(
                          isFootball ? 'Goals' : (isBasketball ? 'Points' : (isBadmintonOrTennis ? 'Points' : 'Points')),
                          style: const TextStyle(fontSize: 10, color: Colors.white60),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(
                    children: [
                      const Text('VS', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Colors.amber)),
                      if (!isCricket) ...[
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(25),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            _matchPeriod,
                            style: const TextStyle(fontSize: 9.5, color: Colors.white70, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        _awayTeamName,
                        style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isCricket
                            ? '$_awayScore/$_awayWickets'
                            : '$_awayScore',
                        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      if (isCricket)
                        Text('($_awayOvers ov)', style: const TextStyle(fontSize: 11, color: Colors.white70))
                      else
                        Text(
                          isFootball ? 'Goals' : (isBasketball ? 'Points' : (isBadmintonOrTennis ? 'Points' : 'Points')),
                          style: const TextStyle(fontSize: 10, color: Colors.white60),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.amber.withAlpha(30),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _getDynamicMatchStatus(),
                style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Colors.amberAccent, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentBattersSection(bool isOrganizer) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('CURRENT BATTERS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.6)),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: _buildBatterCard(batter: _striker, isStriker: true, isOrganizer: isOrganizer)),
            const SizedBox(width: 8),
            Expanded(child: _buildBatterCard(batter: _nonStriker, isStriker: false, isOrganizer: isOrganizer)),
          ],
        ),
        if (isOrganizer) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _openSelectBatterSheet(isStriker: true),
                  icon: const Icon(Icons.person_add_rounded, size: 14),
                  label: const Text('Change Striker', style: TextStyle(fontSize: 11)),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: _swapStriker,
                child: const Text('Swap ⇄', style: TextStyle(fontSize: 11)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _openSelectBatterSheet(isStriker: false),
                  icon: const Icon(Icons.person_add_rounded, size: 14),
                  label: const Text('Change Non-Striker', style: TextStyle(fontSize: 11)),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildWicketFallenAlertBanner(bool isOrganizer) {
    final dismissedName = _lastWicketInfo?['name'] ?? 'Batter';
    final wicketType = _lastWicketInfo?['wicketType'] ?? 'Out';
    final bowlerName = _lastWicketInfo?['bowler'] ?? '';
    final isStrikerVacant = _striker == null;
    final isNonStrikerVacant = _nonStriker == null;

    if (!isStrikerVacant && !isNonStrikerVacant && _lastWicketInfo == null) {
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
                child: const Icon(Icons.warning_rounded, color: Colors.white, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '🚨 WICKET HAS FALLEN! (विकेट गिर गया)',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.redAccent),
                    ),
                    if (_lastWicketInfo != null)
                      Text(
                        '$dismissedName OUT ($wicketType${bowlerName.isNotEmpty ? " • b $bowlerName" : ""})',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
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
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () {
                  _openSelectBatterSheet(
                    isStriker: isStrikerVacant,
                    isNewBatterAfterWicket: true,
                  );
                },
                icon: const Icon(Icons.person_add_alt_1_rounded, size: 16),
                label: Text(
                  isStrikerVacant ? 'CHOOSE NEXT STRIKER BATTER 🏏' : 'CHOOSE NEXT NON-STRIKER BATTER 🏏',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBatterCard({required Map<String, dynamic>? batter, required bool isStriker, required bool isOrganizer}) {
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
          onTap: isOrganizer ? () => _openSelectBatterSheet(isStriker: isStriker, isNewBatterAfterWicket: true) : null,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        isStriker ? '⭐ STRIKER OUT' : 'NON-STRIKER OUT',
                        style: const TextStyle(fontSize: 8.5, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                    const Icon(Icons.warning_amber_rounded, color: Colors.red, size: 16),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Wicket Fallen!',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.red),
                ),
                const SizedBox(height: 2),
                Text(
                  isOrganizer ? 'Tap to choose next batter' : 'Awaiting next batter',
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
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.person_add_alt_1_rounded, color: Colors.white, size: 13),
                        SizedBox(width: 4),
                        Text(
                          'Choose Batter',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10.5),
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

    final name = batter['name'] ?? (isStriker ? 'Select Striker' : 'Select Non-Striker');
    final code = batter['code'] ?? 'ID: PX-IND-XXXX';
    final runs = batter['runs'] ?? 0;
    final balls = batter['balls'] ?? 0;
    final fours = batter['fours'] ?? 0;
    final sixes = batter['sixes'] ?? 0;
    final sr = batter['sr'] ?? 0.0;

    return Card(
      elevation: isStriker ? 2 : 0,
      color: isStriker ? AppColors.primary.withAlpha(12) : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: isStriker ? AppColors.primary : Colors.grey.shade300),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: isOrganizer ? () => _openSelectBatterSheet(isStriker: isStriker) : null,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(isStriker ? '⭐ STRIKER' : 'NON-STRIKER', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: isStriker ? AppColors.primary : Colors.grey)),
                ],
              ),
              const SizedBox(height: 4),
              Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13), overflow: TextOverflow.ellipsis),
              Text(code, style: const TextStyle(fontSize: 9.5, color: Colors.grey)),
              const SizedBox(height: 6),
              Text('$runs Runs ($balls Balls)', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppColors.primaryGreen)),
              Text('$fours × 4  •  $sixes × 6  •  SR: $sr', style: const TextStyle(fontSize: 9.5, color: Colors.grey)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCricketBattingAndBowlerHeader(bool isOrganizer) {
    final isFirstInnings = _activeInnings == 'INNINGS_1';
    final battingTeamName = isFirstInnings ? _homeTeamName : _awayTeamName;
    final bowlingTeamName = isFirstInnings ? _awayTeamName : _homeTeamName;
    final bName = _bowler?['name'] ?? 'Select Bowler';
    final bOvers = _bowler?['overs'] ?? '0.0';
    final bRuns = _bowler?['runs'] ?? 0;
    final bWkts = _bowler?['wickets'] ?? 0;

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
                    const Icon(Icons.sports_cricket_rounded, color: AppColors.primary, size: 16),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        isFirstInnings ? '1st Innings (Batting)' : '2nd Innings (Batting)',
                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  battingTeamName,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  'Bowling: $bowlingTeamName',
                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (isOrganizer) ...[
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: _toggleInnings,
                    icon: const Icon(Icons.swap_horiz_rounded, size: 13),
                    label: const Text('Switch Innings', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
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
                const Row(
                  children: [
                    Icon(Icons.sports_baseball_rounded, color: Colors.deepOrange, size: 16),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Current Bowler',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.deepOrange),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  bName,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '$bOvers ov • $bWkts wkt / $bRuns runs',
                  style: const TextStyle(fontSize: 10, color: Colors.deepOrange, fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (isOrganizer) ...[
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: _openSelectBowlerSheet,
                    icon: const Icon(Icons.sports_baseball_outlined, size: 13),
                    label: const Text('Change Bowler', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickScoringSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('QUICK SCORING', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.6)),
            TextButton.icon(
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: _isSaving ? null : () => _sendScoringEvent(eventType: 'DEDUCT_RUN', eventValue: 1),
              icon: const Icon(Icons.remove_circle_outline, size: 13, color: Colors.orange),
              label: const Text('-1 Run (Deduct)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.orange)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _buildScoreButton('0', () => _sendScoringEvent(eventType: 'RUN', eventValue: 0)),
            const SizedBox(width: 6),
            _buildScoreButton('+1', () => _sendScoringEvent(eventType: 'RUN', eventValue: 1)),
            const SizedBox(width: 6),
            _buildScoreButton('+2', () => _sendScoringEvent(eventType: 'RUN', eventValue: 2)),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            _buildScoreButton('+3', () => _sendScoringEvent(eventType: 'RUN', eventValue: 3)),
            const SizedBox(width: 6),
            _buildScoreButton('+4', () => _sendScoringEvent(eventType: 'FOUR', eventValue: 4), color: AppColors.primaryGreen),
            const SizedBox(width: 6),
            _buildScoreButton('+6', () => _sendScoringEvent(eventType: 'SIX', eventValue: 6), color: Colors.deepPurple),
          ],
        ),
      ],
    );
  }

  Widget _buildScoreButton(String label, VoidCallback onPressed, {Color? color}) {
    return Expanded(
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color ?? AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        onPressed: _isSaving ? null : onPressed,
        child: Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildExtrasSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('EXTRAS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.6)),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: OutlinedButton(onPressed: _isSaving ? null : () => _sendScoringEvent(eventType: 'EXTRA', eventValue: 1, extraType: 'WIDE'), child: const Text('Wide'))),
            const SizedBox(width: 6),
            Expanded(child: OutlinedButton(onPressed: _isSaving ? null : () => _sendScoringEvent(eventType: 'EXTRA', eventValue: 1, extraType: 'NO_BALL'), child: const Text('No Ball'))),
            const SizedBox(width: 6),
            Expanded(child: OutlinedButton(onPressed: _isSaving ? null : () => _sendScoringEvent(eventType: 'EXTRA', eventValue: 1, extraType: 'BYE'), child: const Text('Bye'))),
            const SizedBox(width: 6),
            Expanded(child: OutlinedButton(onPressed: _isSaving ? null : () => _sendScoringEvent(eventType: 'EXTRA', eventValue: 1, extraType: 'LEG_BYE'), child: const Text('Leg Bye'))),
          ],
        ),
      ],
    );
  }

  Widget _buildWicketSection() {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: _isSaving ? null : _openWicketSheet,
            icon: const Icon(Icons.remove_circle_outline_rounded),
            label: const Text('+ WICKET', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 2,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red,
              side: const BorderSide(color: Colors.red),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: _isSaving ? null : () => _sendScoringEvent(eventType: 'DEDUCT_WICKET', eventValue: 1),
            icon: const Icon(Icons.undo_rounded, size: 16),
            label: const Text('-1 Wicket', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }

  Widget _buildThisOverSection() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.withAlpha(15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('THIS OVER', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey)),
              TextButton.icon(
                onPressed: _isSaving ? null : _undoLastEvent,
                icon: const Icon(Icons.undo_rounded, size: 14, color: Colors.orange),
                label: const Text('Undo Last Ball', style: TextStyle(fontSize: 11, color: Colors.orange)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: _recentEvents.take(6).map((evt) {
              final type = (evt['eventType'] ?? '').toString();
              final val = evt['eventValue'] ?? 0;
              final isWicket = type == 'WICKET';
              final text = isWicket ? 'W' : '$val';

              return Container(
                margin: const EdgeInsets.only(right: 8),
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isWicket ? Colors.red : type == 'SIX' || type == 'FOUR' ? AppColors.primaryGreen : AppColors.primary,
                ),
                child: Text(text, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildMoreSection() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _openBallByBallSheet,
                icon: const Icon(Icons.format_list_bulleted_rounded, size: 14),
                label: const Text('Ball-by-Ball', style: TextStyle(fontSize: 10)),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _openFullScorecardSheet,
                icon: const Icon(Icons.bar_chart_rounded, size: 14),
                label: const Text('Scorecard', style: TextStyle(fontSize: 10)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber[800],
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 10),
            ),
            onPressed: _openDeclareWinnerSheet,
            icon: const Icon(Icons.emoji_events_rounded, size: 16),
            label: const Text('🏆 DECLARE WINNER / END MATCH', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }

  Widget _buildPublishButton() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.primaryGreen.withAlpha(20),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primaryGreen),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.bolt_rounded, color: AppColors.primaryGreen, size: 20),
          const SizedBox(width: 8),
          const Text(
            '⚡ Live Backend Auto-Sync Active',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.primaryGreen),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.refresh_rounded, size: 18, color: AppColors.primaryGreen),
            onPressed: _isSaving ? null : _loadScorecard,
            tooltip: 'Sync Now',
          ),
        ],
      ),
    );
  }

  Widget _buildActiveTeamSelector() {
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
              onTap: () => setState(() => _isHomeTeamSelected = true),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                decoration: BoxDecoration(
                  color: _isHomeTeamSelected ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _isHomeTeamSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
                      size: 15,
                      color: _isHomeTeamSelected ? Colors.white : Colors.grey,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        _homeTeamName,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: _isHomeTeamSelected ? Colors.white : Colors.grey[800],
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
              onTap: () => setState(() => _isHomeTeamSelected = false),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                decoration: BoxDecoration(
                  color: !_isHomeTeamSelected ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      !_isHomeTeamSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
                      size: 15,
                      color: !_isHomeTeamSelected ? Colors.white : Colors.grey,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        _awayTeamName,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: !_isHomeTeamSelected ? Colors.white : Colors.grey[800],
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

  Widget _buildFootballScoringSection(bool isOrganizer) {
    final activeTeamName = _isHomeTeamSelected ? _homeTeamName : _awayTeamName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('ACTIVE TEAM FOR SCORING'),
        const SizedBox(height: 8),
        _buildActiveTeamSelector(),
        const SizedBox(height: 12),
        _buildActivePlayerScorerSelector(),
        const SizedBox(height: 8),
        _buildSectionHeader('MATCH PERIOD'),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: ['1st Half', 'Halftime', '2nd Half', 'Extra Time', 'Full Time'].map((period) {
              final isSel = _matchPeriod == period;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text(period, style: TextStyle(fontSize: 11, fontWeight: isSel ? FontWeight.bold : FontWeight.normal)),
                  selected: isSel,
                  onSelected: (val) {
                    if (val) setState(() => _matchPeriod = period);
                  },
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),
        _buildSectionHeader('MATCH ACTIONS ($activeTeamName)'),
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
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryGreen, foregroundColor: Colors.white),
              onPressed: () => _sendScoringEvent(eventType: 'GOAL', eventValue: 1),
              icon: const Icon(Icons.sports_soccer_rounded, size: 18),
              label: const Text('⚽ Goal (+1)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
              onPressed: () => _sendScoringEvent(eventType: 'PENALTY', eventValue: 1),
              icon: const Icon(Icons.gps_fixed_rounded, size: 18),
              label: const Text('🎯 Penalty (+1)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.amber[800], foregroundColor: Colors.white),
              onPressed: () => _sendScoringEvent(eventType: 'YELLOW_CARD', eventValue: 0),
              icon: const Icon(Icons.style_rounded, size: 18),
              label: const Text('🟨 Yellow Card', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red[700], foregroundColor: Colors.white),
              onPressed: () => _sendScoringEvent(eventType: 'RED_CARD', eventValue: 0),
              icon: const Icon(Icons.style_rounded, size: 18),
              label: const Text('🟥 Red Card', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple, foregroundColor: Colors.white),
              onPressed: () => _sendScoringEvent(eventType: 'OWN_GOAL', eventValue: 1),
              icon: const Icon(Icons.undo_rounded, size: 18),
              label: const Text('↩️ Own Goal', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blueGrey, foregroundColor: Colors.white),
              onPressed: () => _sendScoringEvent(eventType: 'CORNER', eventValue: 0),
              icon: const Icon(Icons.flag_rounded, size: 18),
              label: const Text('🚩 Corner Kick', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                onPressed: () => _sendScoringEvent(eventType: 'DEDUCT', eventValue: 1),
                icon: const Icon(Icons.remove_circle_outline, size: 16),
                label: const Text('-1 Goal (Deduct)', style: TextStyle(fontSize: 11)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _undoLastEvent,
                icon: const Icon(Icons.undo, size: 16),
                label: const Text('Undo Last Event', style: TextStyle(fontSize: 11)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBasketballScoringSection(bool isOrganizer) {
    final activeTeamName = _isHomeTeamSelected ? _homeTeamName : _awayTeamName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('ACTIVE TEAM FOR SCORING'),
        const SizedBox(height: 8),
        _buildActiveTeamSelector(),
        const SizedBox(height: 12),
        _buildActivePlayerScorerSelector(),
        const SizedBox(height: 8),
        _buildSectionHeader('QUARTER / PERIOD'),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: ['Q1', 'Q2', 'Halftime', 'Q3', 'Q4', 'Overtime', 'Final'].map((quarter) {
              final isSel = _matchPeriod == quarter;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text(quarter, style: TextStyle(fontSize: 11, fontWeight: isSel ? FontWeight.bold : FontWeight.normal)),
                  selected: isSel,
                  onSelected: (val) {
                    if (val) setState(() => _matchPeriod = quarter);
                  },
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),
        _buildSectionHeader('BASKETBALL POINTS ($activeTeamName)'),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => _sendScoringEvent(eventType: 'SCORE', eventValue: 1),
                child: const Column(
                  children: [
                    Text('+1', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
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
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => _sendScoringEvent(eventType: 'SCORE', eventValue: 2),
                child: const Column(
                  children: [
                    Text('+2', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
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
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => _sendScoringEvent(eventType: 'SCORE', eventValue: 3),
                child: const Column(
                  children: [
                    Text('+3', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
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
                style: ElevatedButton.styleFrom(backgroundColor: Colors.amber[800], foregroundColor: Colors.white),
                onPressed: () => _sendScoringEvent(eventType: 'FOUL', eventValue: 0),
                icon: const Icon(Icons.warning_amber_rounded, size: 16),
                label: const Text('Team Foul', style: TextStyle(fontSize: 11)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blueGrey, foregroundColor: Colors.white),
                onPressed: () => _sendScoringEvent(eventType: 'TIMEOUT', eventValue: 0),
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
                onPressed: () => _sendScoringEvent(eventType: 'DEDUCT', eventValue: 1),
                icon: const Icon(Icons.remove_circle_outline, size: 16),
                label: const Text('-1 Pt', style: TextStyle(fontSize: 11)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _undoLastEvent,
                icon: const Icon(Icons.undo, size: 16),
                label: const Text('Undo Last Event', style: TextStyle(fontSize: 11)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBadmintonTennisScoringSection(bool isOrganizer) {
    final activeTeamName = _isHomeTeamSelected ? _homeTeamName : _awayTeamName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('ACTIVE PLAYER / TEAM FOR SCORING'),
        const SizedBox(height: 8),
        _buildActiveTeamSelector(),
        const SizedBox(height: 12),
        _buildActivePlayerScorerSelector(),
        const SizedBox(height: 8),
        _buildSectionHeader('GAME / SET CONTROL'),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: ['Set 1', 'Set 2', 'Set 3', 'Decider Set', 'Match Completed'].map((set) {
              final isSel = _matchPeriod == set;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text(set, style: TextStyle(fontSize: 11, fontWeight: isSel ? FontWeight.bold : FontWeight.normal)),
                  selected: isSel,
                  onSelected: (val) {
                    if (val) setState(() => _matchPeriod = set);
                  },
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),
        _buildSectionHeader('POINTS & ACTIONS ($activeTeamName)'),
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
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryGreen, foregroundColor: Colors.white),
              onPressed: () => _sendScoringEvent(eventType: 'SCORE', eventValue: 1),
              icon: const Icon(Icons.add_circle_outline, size: 18),
              label: const Text('+1 Point', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.amber[800], foregroundColor: Colors.white),
              onPressed: () => _sendScoringEvent(eventType: 'ACE', eventValue: 1),
              icon: const Icon(Icons.flash_on_rounded, size: 18),
              label: const Text('⚡ Service Ace (+1)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple, foregroundColor: Colors.white),
              onPressed: () => _sendScoringEvent(eventType: 'SET_WON', eventValue: 1),
              icon: const Icon(Icons.emoji_events_rounded, size: 18),
              label: const Text('🏆 Set Won', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red[700], foregroundColor: Colors.white),
              onPressed: () => _sendScoringEvent(eventType: 'FAULT', eventValue: 0),
              icon: const Icon(Icons.block_rounded, size: 18),
              label: const Text('❌ Fault / Out', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                onPressed: () => _sendScoringEvent(eventType: 'DEDUCT', eventValue: 1),
                icon: const Icon(Icons.remove_circle_outline, size: 16),
                label: const Text('-1 Point', style: TextStyle(fontSize: 11)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _undoLastEvent,
                icon: const Icon(Icons.undo, size: 16),
                label: const Text('Undo Last Point', style: TextStyle(fontSize: 11)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildKabaddiScoringSection(bool isOrganizer) {
    final activeTeamName = _isHomeTeamSelected ? _homeTeamName : _awayTeamName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('ACTIVE RAIDING TEAM'),
        const SizedBox(height: 8),
        _buildActiveTeamSelector(),
        const SizedBox(height: 12),
        _buildActivePlayerScorerSelector(),
        const SizedBox(height: 8),
        _buildSectionHeader('MATCH HALF'),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: ['1st Half', 'Halftime', '2nd Half', 'Full Time'].map((half) {
              final isSel = _matchPeriod == half;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text(half, style: TextStyle(fontSize: 11, fontWeight: isSel ? FontWeight.bold : FontWeight.normal)),
                  selected: isSel,
                  onSelected: (val) {
                    if (val) setState(() => _matchPeriod = half);
                  },
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),
        _buildSectionHeader('KABADDI ACTIONS ($activeTeamName)'),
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
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryGreen, foregroundColor: Colors.white),
              onPressed: () => _sendScoringEvent(eventType: 'SCORE', eventValue: 1),
              icon: const Icon(Icons.touch_app_rounded, size: 18),
              label: const Text('Touch Point (+1)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
              onPressed: () => _sendScoringEvent(eventType: 'SCORE', eventValue: 1),
              icon: const Icon(Icons.star_rounded, size: 18),
              label: const Text('Bonus Point (+1)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.deepOrange, foregroundColor: Colors.white),
              onPressed: () => _sendScoringEvent(eventType: 'SCORE', eventValue: 3),
              icon: const Icon(Icons.bolt_rounded, size: 18),
              label: const Text('⚡ Super Raid (+3)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white),
              onPressed: () => _sendScoringEvent(eventType: 'SCORE', eventValue: 1),
              icon: const Icon(Icons.shield_rounded, size: 18),
              label: const Text('Tackle Point (+1)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.purple, foregroundColor: Colors.white),
              onPressed: () => _sendScoringEvent(eventType: 'SCORE', eventValue: 2),
              icon: const Icon(Icons.security_rounded, size: 18),
              label: const Text('Super Tackle (+2)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red[700], foregroundColor: Colors.white),
              onPressed: () => _sendScoringEvent(eventType: 'SCORE', eventValue: 2),
              icon: const Icon(Icons.people_alt_rounded, size: 18),
              label: const Text('All-Out (+2)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                onPressed: () => _sendScoringEvent(eventType: 'DEDUCT', eventValue: 1),
                icon: const Icon(Icons.remove_circle_outline, size: 16),
                label: const Text('-1 Pt', style: TextStyle(fontSize: 11)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _undoLastEvent,
                icon: const Icon(Icons.undo, size: 16),
                label: const Text('Undo Last Raid/Tackle', style: TextStyle(fontSize: 11)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGeneralScoringSection(bool isOrganizer) {
    final activeTeamName = _isHomeTeamSelected ? _homeTeamName : _awayTeamName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('ACTIVE TEAM FOR SCORING'),
        const SizedBox(height: 8),
        _buildActiveTeamSelector(),
        const SizedBox(height: 12),
        _buildActivePlayerScorerSelector(),
        const SizedBox(height: 8),
        _buildSectionHeader('SCORE POINTS ($activeTeamName)'),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () => _sendScoringEvent(eventType: 'SCORE', eventValue: 1),
                child: const Text('+1 Point', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () => _sendScoringEvent(eventType: 'SCORE', eventValue: 2),
                child: const Text('+2 Points', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () => _sendScoringEvent(eventType: 'SCORE', eventValue: 3),
                child: const Text('+3 Points', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.amber[800], foregroundColor: Colors.white),
                onPressed: () => _sendScoringEvent(eventType: 'FOUL', eventValue: 0),
                icon: const Icon(Icons.warning_amber_rounded, size: 16),
                label: const Text('Foul / Warning', style: TextStyle(fontSize: 11)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                onPressed: () => _sendScoringEvent(eventType: 'DEDUCT', eventValue: 1),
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
            onPressed: _undoLastEvent,
            icon: const Icon(Icons.undo, size: 16),
            label: const Text('Undo Last Score Event', style: TextStyle(fontSize: 12)),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.6),
    );
  }

  Widget _buildActivePlayerScorerSelector() {
    final activeTeamId = _isHomeTeamSelected ? _homeTeamId : _awayTeamId;
    final teamPlayers = _registeredPlayers.where((p) => p['teamId'] == activeTeamId || activeTeamId.isEmpty).toList();
    if (teamPlayers.isEmpty) return const SizedBox.shrink();

    if (_selectedScorerId == null || !teamPlayers.any((p) => p['id']?.toString() == _selectedScorerId)) {
      _selectedScorerId = teamPlayers.first['id']?.toString();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('ATTRIBUTED PLAYER (SELECT WHO SCORED / ACTED)'),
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
              value: _selectedScorerId,
              isExpanded: true,
              items: teamPlayers.map((p) {
                final pName = p['name'] ?? 'Player';
                final pRole = p['role'] ?? 'Player';
                return DropdownMenuItem<String>(
                  value: p['id']?.toString(),
                  child: Row(
                    children: [
                      const Icon(Icons.person_outline_rounded, size: 16, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          pName,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: AppColors.primary.withAlpha(20), borderRadius: BorderRadius.circular(4)),
                        child: Text(pRole, style: const TextStyle(fontSize: 10, color: AppColors.primary, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedScorerId = val);
              },
            ),
          ),
        ),
        const SizedBox(height: 14),
      ],
    );
  }

  Widget _buildLiveSquadScorecardSection() {
    final normSport = LiveMatchScoringUtils.normalizeSport(_sportName);
    final isCricket = normSport == 'Cricket';
    final isFootball = normSport == 'Football';
    final isBasketball = normSport == 'Basketball';
    final isKabaddi = normSport == 'Kabaddi';

    final isFirstInnings = _activeInnings == 'INNINGS_1';
    final currentBattingTeamId = isFirstInnings ? _homeTeamId : _awayTeamId;
    final currentBowlingTeamId = isFirstInnings ? _awayTeamId : _homeTeamId;

    final selectedBattingTeamId = _scorecardViewTeamId.isNotEmpty
        ? _scorecardViewTeamId
        : currentBattingTeamId;
    final selectedBowlingTeamId = _scorecardViewTeamId.isNotEmpty
        ? (_scorecardViewTeamId == _homeTeamId ? _awayTeamId : _homeTeamId)
        : currentBowlingTeamId;

    final battingTeamName = selectedBattingTeamId == _homeTeamId ? _homeTeamName : _awayTeamName;
    final bowlingTeamName = selectedBowlingTeamId == _homeTeamId ? _homeTeamName : _awayTeamName;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withAlpha(50)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      isCricket ? Icons.sports_cricket_rounded : isFootball ? Icons.sports_soccer_rounded : Icons.scoreboard_rounded,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'LIVE SQUAD SCORECARD',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 0.5),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _openFullScorecardSheet,
                      icon: const Icon(Icons.fullscreen_rounded, size: 14),
                      label: const Text('Full View', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Team Switcher Choice Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: const Text('Current Innings', style: TextStyle(fontSize: 10.5)),
                        selected: _scorecardViewTeamId.isEmpty,
                        selectedColor: AppColors.primary.withAlpha(40),
                        onSelected: (val) {
                          if (val) setState(() => _scorecardViewTeamId = '');
                        },
                      ),
                      const SizedBox(width: 6),
                      ChoiceChip(
                        label: Text(_homeTeamName, style: const TextStyle(fontSize: 10.5)),
                        selected: _scorecardViewTeamId == _homeTeamId,
                        selectedColor: AppColors.primary.withAlpha(40),
                        onSelected: (val) {
                          if (val) setState(() => _scorecardViewTeamId = _homeTeamId);
                        },
                      ),
                      const SizedBox(width: 6),
                      ChoiceChip(
                        label: Text(_awayTeamName, style: const TextStyle(fontSize: 10.5)),
                        selected: _scorecardViewTeamId == _awayTeamId,
                        selectedColor: AppColors.primary.withAlpha(40),
                        onSelected: (val) {
                          if (val) setState(() => _scorecardViewTeamId = _awayTeamId);
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          if (isCricket) ...[
            // Cricket Batting Card
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                children: [
                  const Text('🏏 Batting:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 6),
                  Text(battingTeamName, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary)),
                ],
              ),
            ),
            _buildCricketBattingTable(selectedBattingTeamId),

            const SizedBox(height: 10),
            const Divider(height: 1),

            // Cricket Bowling Card
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                children: [
                  const Text('⚾ Bowling:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 6),
                  Text(bowlingTeamName, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.deepOrange)),
                ],
              ),
            ),
            _buildCricketBowlingTable(selectedBowlingTeamId),
          ] else if (isFootball) ...[
            _buildSportSquadTable(title: '⚽ $_homeTeamName', teamId: _homeTeamId, sportType: 'football'),
            const Divider(height: 1),
            _buildSportSquadTable(title: '⚽ $_awayTeamName', teamId: _awayTeamId, sportType: 'football'),
          ] else if (isBasketball) ...[
            _buildSportSquadTable(title: '🏀 $_homeTeamName', teamId: _homeTeamId, sportType: 'basketball'),
            const Divider(height: 1),
            _buildSportSquadTable(title: '🏀 $_awayTeamName', teamId: _awayTeamId, sportType: 'basketball'),
          ] else if (isKabaddi) ...[
            _buildSportSquadTable(title: '🤼 $_homeTeamName', teamId: _homeTeamId, sportType: 'kabaddi'),
            const Divider(height: 1),
            _buildSportSquadTable(title: '🤼 $_awayTeamName', teamId: _awayTeamId, sportType: 'kabaddi'),
          ] else ...[
            _buildSportSquadTable(title: '🎯 $_homeTeamName', teamId: _homeTeamId, sportType: 'general'),
            const Divider(height: 1),
            _buildSportSquadTable(title: '🎯 $_awayTeamName', teamId: _awayTeamId, sportType: 'general'),
          ],
        ],
      ),
    );
  }

  Widget _buildCricketBattingTable(String teamId) {
    final teamBatters = _registeredPlayers.where((p) => p['teamId'] == teamId || teamId.isEmpty).toList();
    if (teamBatters.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(12),
        child: Text('No registered batters found', style: TextStyle(fontSize: 11, color: Colors.grey)),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columnSpacing: 16,
        horizontalMargin: 14,
        headingRowHeight: 32,
        dataRowMinHeight: 36,
        dataRowMaxHeight: 40,
        headingTextStyle: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Colors.grey),
        columns: const [
          DataColumn(label: Text('BATTER')),
          DataColumn(label: Text('STATUS')),
          DataColumn(label: Text('R', style: TextStyle(fontWeight: FontWeight.bold))),
          DataColumn(label: Text('B')),
          DataColumn(label: Text('4s')),
          DataColumn(label: Text('6s')),
          DataColumn(label: Text('SR')),
        ],
        rows: teamBatters.map((p) {
          final pId = p['id']?.toString() ?? '';
          final pName = p['name']?.toString() ?? 'Player';
          final isStriker = _striker?['id'] == pId;
          final isNonStriker = _nonStriker?['id'] == pId;
          final runs = isStriker ? (_striker?['runs'] ?? 0) : isNonStriker ? (_nonStriker?['runs'] ?? 0) : (p['runs'] ?? 0);
          final balls = isStriker ? (_striker?['balls'] ?? 0) : isNonStriker ? (_nonStriker?['balls'] ?? 0) : (p['balls'] ?? 0);
          final fours = isStriker ? (_striker?['fours'] ?? 0) : isNonStriker ? (_nonStriker?['fours'] ?? 0) : (p['fours'] ?? 0);
          final sixes = isStriker ? (_striker?['sixes'] ?? 0) : isNonStriker ? (_nonStriker?['sixes'] ?? 0) : (p['sixes'] ?? 0);
          final sr = balls > 0 ? (runs / balls) * 100 : 0.0;
          final isOut = p['isOut'] == true;
          final dismissalText = isOut
              ? (p['dismissalText'] ?? 'out')
              : (isStriker || isNonStriker ? 'batting' : (balls > 0 ? 'not out' : 'yet to bat'));

          return DataRow(
            color: WidgetStateProperty.resolveWith<Color?>((states) {
              if (isOut) return Colors.red.withAlpha(20);
              if (isStriker) return AppColors.primary.withAlpha(20);
              if (isNonStriker) return Colors.blue.withAlpha(12);
              return null;
            }),
            cells: [
              DataCell(
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isStriker) const Text('⭐ ', style: TextStyle(fontSize: 10)),
                    Text(
                      pName,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: (isStriker || isNonStriker || isOut) ? FontWeight.bold : FontWeight.w500,
                        color: isOut ? Colors.red : (isStriker ? AppColors.primary : null),
                      ),
                    ),
                  ],
                ),
              ),
              DataCell(
                isOut
                    ? Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.red.withAlpha(25),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: Colors.red.withAlpha(90)),
                        ),
                        child: Text(
                          dismissalText.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 9.5,
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )
                    : Text(
                        dismissalText,
                        style: TextStyle(
                          fontSize: 10,
                          color: (isStriker || isNonStriker) ? AppColors.primaryGreen : Colors.grey,
                          fontWeight: (isStriker || isNonStriker) ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
              ),
              DataCell(Text('$runs', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5))),
              DataCell(Text('$balls', style: const TextStyle(fontSize: 11))),
              DataCell(Text('$fours', style: const TextStyle(fontSize: 11))),
              DataCell(Text('$sixes', style: const TextStyle(fontSize: 11))),
              DataCell(Text(sr.toStringAsFixed(1), style: const TextStyle(fontSize: 10.5, color: Colors.grey))),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCricketBowlingTable(String teamId) {
    final teamBowlers = _registeredPlayers.where((p) => p['teamId'] == teamId || teamId.isEmpty).toList();
    if (teamBowlers.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(12),
        child: Text('No registered bowlers found', style: TextStyle(fontSize: 11, color: Colors.grey)),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columnSpacing: 20,
        horizontalMargin: 14,
        headingRowHeight: 32,
        dataRowMinHeight: 36,
        dataRowMaxHeight: 40,
        headingTextStyle: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Colors.grey),
        columns: const [
          DataColumn(label: Text('BOWLER')),
          DataColumn(label: Text('O')),
          DataColumn(label: Text('R')),
          DataColumn(label: Text('W', style: TextStyle(fontWeight: FontWeight.bold))),
          DataColumn(label: Text('ECON')),
        ],
        rows: teamBowlers.map((p) {
          final pId = p['id']?.toString() ?? '';
          final pName = p['name']?.toString() ?? 'Player';
          final isCurrent = _bowler?['id'] == pId;
          final overs = isCurrent ? (_bowler?['overs'] ?? '0.0') : (p['overs'] ?? '0.0');
          final runs = isCurrent ? (_bowler?['runs'] ?? 0) : (p['runsConceded'] ?? p['runs'] ?? 0);
          final wickets = isCurrent ? (_bowler?['wickets'] ?? 0) : (p['wicketsTaken'] ?? p['wickets'] ?? 0);
          final econ = isCurrent ? (_bowler?['economy'] ?? 0.0) : ((p['economy'] as num?)?.toDouble() ?? 0.0);

          return DataRow(
            color: WidgetStateProperty.resolveWith<Color?>((states) {
              if (isCurrent) return Colors.orange.withAlpha(20);
              return null;
            }),
            cells: [
              DataCell(
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isCurrent) const Text('⚾ ', style: TextStyle(fontSize: 10)),
                    Text(
                      pName,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
                        color: isCurrent ? Colors.deepOrange : null,
                      ),
                    ),
                  ],
                ),
              ),
              DataCell(Text('$overs', style: const TextStyle(fontSize: 11))),
              DataCell(Text('$runs', style: const TextStyle(fontSize: 11))),
              DataCell(Text('$wickets', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5, color: Colors.red))),
              DataCell(Text(econ.toStringAsFixed(1), style: const TextStyle(fontSize: 10.5, color: Colors.grey))),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSportSquadTable({required String title, required String teamId, required String sportType}) {
    final teamPlayers = _registeredPlayers.where((p) => p['teamId'] == teamId || teamId.isEmpty).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary)),
        ),
        if (teamPlayers.isEmpty)
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text('No players registered for this team', style: TextStyle(fontSize: 11, color: Colors.grey)),
          )
        else
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columnSpacing: 16,
              horizontalMargin: 14,
              headingRowHeight: 32,
              dataRowMinHeight: 36,
              dataRowMaxHeight: 40,
              headingTextStyle: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Colors.grey),
              columns: sportType == 'football'
                  ? const [
                      DataColumn(label: Text('PLAYER')),
                      DataColumn(label: Text('ROLE')),
                      DataColumn(label: Text('⚽ GOALS')),
                      DataColumn(label: Text('🟨 YEL')),
                      DataColumn(label: Text('🟥 RED')),
                    ]
                  : sportType == 'basketball'
                      ? const [
                          DataColumn(label: Text('PLAYER')),
                          DataColumn(label: Text('ROLE')),
                          DataColumn(label: Text('PTS')),
                          DataColumn(label: Text('3PM')),
                          DataColumn(label: Text('FT')),
                          DataColumn(label: Text('FOULS')),
                        ]
                      : sportType == 'kabaddi'
                          ? const [
                              DataColumn(label: Text('PLAYER')),
                              DataColumn(label: Text('ROLE')),
                              DataColumn(label: Text('TOTAL')),
                              DataColumn(label: Text('RAID')),
                              DataColumn(label: Text('TACKLE')),
                            ]
                          : const [
                              DataColumn(label: Text('PLAYER')),
                              DataColumn(label: Text('ROLE')),
                              DataColumn(label: Text('POINTS')),
                              DataColumn(label: Text('FOULS')),
                            ],
              rows: teamPlayers.map((p) {
                final pName = p['name']?.toString() ?? 'Player';
                final pRole = p['role']?.toString() ?? 'Player';
                final isSelected = _selectedScorerId == p['id']?.toString();

                if (sportType == 'football') {
                  final goals = p['goals'] ?? 0;
                  final yellow = p['yellowCards'] ?? 0;
                  final red = p['redCards'] ?? 0;
                  return DataRow(
                    selected: isSelected,
                    onSelectChanged: (_) => setState(() => _selectedScorerId = p['id']?.toString()),
                    cells: [
                      DataCell(Text(pName, style: TextStyle(fontSize: 11.5, fontWeight: isSelected ? FontWeight.bold : FontWeight.w500))),
                      DataCell(Text(pRole, style: const TextStyle(fontSize: 10, color: Colors.grey))),
                      DataCell(Text('$goals', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5, color: AppColors.primaryGreen))),
                      DataCell(Text('$yellow', style: const TextStyle(fontSize: 11, color: Colors.amber))),
                      DataCell(Text('$red', style: const TextStyle(fontSize: 11, color: Colors.red))),
                    ],
                  );
                } else if (sportType == 'basketball') {
                  final pts = p['points'] ?? 0;
                  final tpm = p['threePointers'] ?? 0;
                  final ft = p['freeThrows'] ?? 0;
                  final fouls = p['fouls'] ?? 0;
                  return DataRow(
                    selected: isSelected,
                    onSelectChanged: (_) => setState(() => _selectedScorerId = p['id']?.toString()),
                    cells: [
                      DataCell(Text(pName, style: TextStyle(fontSize: 11.5, fontWeight: isSelected ? FontWeight.bold : FontWeight.w500))),
                      DataCell(Text(pRole, style: const TextStyle(fontSize: 10, color: Colors.grey))),
                      DataCell(Text('$pts', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5, color: Colors.orange))),
                      DataCell(Text('$tpm', style: const TextStyle(fontSize: 11))),
                      DataCell(Text('$ft', style: const TextStyle(fontSize: 11))),
                      DataCell(Text('$fouls', style: const TextStyle(fontSize: 11, color: Colors.red))),
                    ],
                  );
                } else if (sportType == 'kabaddi') {
                  final total = p['points'] ?? p['totalPoints'] ?? 0;
                  final raid = p['touchPoints'] ?? p['raidPoints'] ?? 0;
                  final tackle = p['tacklePoints'] ?? 0;
                  return DataRow(
                    selected: isSelected,
                    onSelectChanged: (_) => setState(() => _selectedScorerId = p['id']?.toString()),
                    cells: [
                      DataCell(Text(pName, style: TextStyle(fontSize: 11.5, fontWeight: isSelected ? FontWeight.bold : FontWeight.w500))),
                      DataCell(Text(pRole, style: const TextStyle(fontSize: 10, color: Colors.grey))),
                      DataCell(Text('$total', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5, color: Colors.deepPurple))),
                      DataCell(Text('$raid', style: const TextStyle(fontSize: 11))),
                      DataCell(Text('$tackle', style: const TextStyle(fontSize: 11))),
                    ],
                  );
                } else {
                  final pts = p['points'] ?? p['score'] ?? 0;
                  final fouls = p['fouls'] ?? p['faults'] ?? 0;
                  return DataRow(
                    selected: isSelected,
                    onSelectChanged: (_) => setState(() => _selectedScorerId = p['id']?.toString()),
                    cells: [
                      DataCell(Text(pName, style: TextStyle(fontSize: 11.5, fontWeight: isSelected ? FontWeight.bold : FontWeight.w500))),
                      DataCell(Text(pRole, style: const TextStyle(fontSize: 10, color: Colors.grey))),
                      DataCell(Text('$pts', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5, color: AppColors.primary))),
                      DataCell(Text('$fouls', style: const TextStyle(fontSize: 11, color: Colors.red))),
                    ],
                  );
                }
              }).toList(),
            ),
          ),
      ],
    );
  }
}
