import 'package:flutter/material.dart';
import '../../../../../app/theme/app_colors.dart';

import '../../../../../core/localization/app_localizations.dart';
class CricketQuickKeypad extends StatelessWidget {
  final bool isSaving;
  final List<Map<String, dynamic>> recentEvents;
  final void Function(
      {required String eventType,
      required int eventValue,
      String? extraType}) onSendScoringEvent;
  final VoidCallback onUndoLastEvent;
  final VoidCallback onOpenWicketSheet;
  final VoidCallback onOpenBallByBall;
  final VoidCallback onOpenFullScorecard;
  final VoidCallback onOpenDeclareWinner;
  final VoidCallback onSyncNow;

  const CricketQuickKeypad({
    super.key,
    required this.isSaving,
    required this.recentEvents,
    required this.onSendScoringEvent,
    required this.onUndoLastEvent,
    required this.onOpenWicketSheet,
    required this.onOpenBallByBall,
    required this.onOpenFullScorecard,
    required this.onOpenDeclareWinner,
    required this.onSyncNow,
  });

  Widget _buildScoreButton(String label, VoidCallback onPressed,
      {Color? color}) {
    return Expanded(
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color ?? AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        onPressed: isSaving ? null : onPressed,
        child: Text(label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Quick Scoring Row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              context.tr('QUICK SCORING'),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                letterSpacing: 0.6,
              ),
            ),
            TextButton.icon(
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: isSaving
                  ? null
                  : () => onSendScoringEvent(
                      eventType: 'DEDUCT_RUN', eventValue: 1),
              icon: const Icon(Icons.remove_circle_outline,
                  size: 13, color: Colors.orange),
              label: Text(
                context.tr('-1 Run (Deduct)'),
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _buildScoreButton(
                '0', () => onSendScoringEvent(eventType: 'RUN', eventValue: 0)),
            const SizedBox(width: 6),
            _buildScoreButton('+1',
                () => onSendScoringEvent(eventType: 'RUN', eventValue: 1)),
            const SizedBox(width: 6),
            _buildScoreButton('+2',
                () => onSendScoringEvent(eventType: 'RUN', eventValue: 2)),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            _buildScoreButton('+3',
                () => onSendScoringEvent(eventType: 'RUN', eventValue: 3)),
            const SizedBox(width: 6),
            _buildScoreButton(
              '+4',
              () => onSendScoringEvent(eventType: 'FOUR', eventValue: 4),
              color: AppColors.primaryGreen,
            ),
            const SizedBox(width: 6),
            _buildScoreButton(
              '+6',
              () => onSendScoringEvent(eventType: 'SIX', eventValue: 6),
              color: Colors.deepPurple,
            ),
          ],
        ),
        const SizedBox(height: 16),

        // 2. Extras Controls
        Text(
          context.tr('EXTRAS'),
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
              child: OutlinedButton(
                onPressed: isSaving
                    ? null
                    : () => onSendScoringEvent(
                        eventType: 'EXTRA', eventValue: 1, extraType: 'WIDE'),
                child: Text(context.tr('Wide')),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: OutlinedButton(
                onPressed: isSaving
                    ? null
                    : () => onSendScoringEvent(
                        eventType: 'EXTRA',
                        eventValue: 1,
                        extraType: 'NO_BALL'),
                child: Text(context.tr('No Ball')),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: OutlinedButton(
                onPressed: isSaving
                    ? null
                    : () => onSendScoringEvent(
                        eventType: 'EXTRA', eventValue: 1, extraType: 'BYE'),
                child: Text(context.tr('Bye')),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: OutlinedButton(
                onPressed: isSaving
                    ? null
                    : () => onSendScoringEvent(
                        eventType: 'EXTRA',
                        eventValue: 1,
                        extraType: 'LEG_BYE'),
                child: Text(context.tr('Leg Bye')),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // 3. Wicket Controls
        Row(
          children: [
            Expanded(
              flex: 3,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: isSaving ? null : onOpenWicketSheet,
                icon: const Icon(Icons.remove_circle_outline_rounded),
                label: Text(context.tr('+ WICKET'),
                    style:
                        TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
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
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: isSaving
                    ? null
                    : () => onSendScoringEvent(
                        eventType: 'DEDUCT_WICKET', eventValue: 1),
                icon: const Icon(Icons.undo_rounded, size: 16),
                label: Text(context.tr('-1 Wicket'),
                    style:
                        TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // 4. This Over timeline
        Container(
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
                  Text(context.tr('THIS OVER'),
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey)),
                  TextButton.icon(
                    onPressed: isSaving ? null : onUndoLastEvent,
                    icon: const Icon(Icons.undo_rounded,
                        size: 14, color: Colors.orange),
                    label: Text(context.tr('Undo Last Ball'),
                        style: TextStyle(fontSize: 11, color: Colors.orange)),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: recentEvents.take(6).map((evt) {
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
                      color: isWicket
                          ? Colors.red
                          : type == 'SIX' || type == 'FOUR'
                              ? AppColors.primaryGreen
                              : AppColors.primary,
                    ),
                    child: Text(
                      text,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 11),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 5. More Options (Ball by ball, Scorecard, Declare Winner)
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onOpenBallByBall,
                icon: const Icon(Icons.format_list_bulleted_rounded, size: 14),
                label:
                    Text(context.tr('Ball-by-Ball'), style: TextStyle(fontSize: 10)),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onOpenFullScorecard,
                icon: const Icon(Icons.bar_chart_rounded, size: 14),
                label: Text(context.tr('Scorecard'), style: TextStyle(fontSize: 10)),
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
            onPressed: onOpenDeclareWinner,
            icon: const Icon(Icons.emoji_events_rounded, size: 16),
            label: Text(context.tr('🏆 DECLARE WINNER / END MATCH'),
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
          ),
        ),
        const SizedBox(height: 16),

        // 6. Backend Auto-Sync Banner
        Container(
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
              const Icon(Icons.bolt_rounded,
                  color: AppColors.primaryGreen, size: 20),
              const SizedBox(width: 8),
              Text(
                context.tr('⚡ Live Backend Auto-Sync Active'),
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryGreen),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.refresh_rounded,
                    size: 18, color: AppColors.primaryGreen),
                onPressed: isSaving ? null : onSyncNow,
                tooltip: context.tr('Sync Now'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
