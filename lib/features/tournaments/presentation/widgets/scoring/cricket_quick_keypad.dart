import 'package:flutter/material.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../core/localization/app_localizations.dart';

class CricketQuickKeypad extends StatelessWidget {
  final bool isSaving;
  final List<Map<String, dynamic>> recentEvents;
  final void Function({
    required String eventType,
    required int eventValue,
    String? extraType,
  }) onSendScoringEvent;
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

  Widget _buildTactileRunButton(
    BuildContext context, {
    required String label,
    String? sublabel,
    required VoidCallback onPressed,
    bool highlighted = false,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = highlighted
        ? const Color(0xFF16A34A)
        : (isDark ? const Color(0xFF1E293B) : Colors.white);
    final fgColor = highlighted
        ? Colors.white
        : (isDark ? Colors.white : const Color(0xFF0F172A));
    final borderColor = highlighted
        ? const Color(0xFF15803D)
        : (isDark ? Colors.white24 : const Color(0xFFE2E8F0));

    return Expanded(
      child: Material(
        color: bgColor,
        elevation: highlighted ? 2 : 1,
        shadowColor: highlighted
            ? const Color(0xFF16A34A).withAlpha(70)
            : Colors.black.withAlpha(20),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: isSaving ? null : onPressed,
          child: Container(
            height: 62,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderColor, width: 1.4),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: isSaving ? fgColor.withAlpha(110) : fgColor,
                    height: 1.0,
                  ),
                ),
                if (sublabel != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    sublabel,
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: (isSaving ? fgColor.withAlpha(90) : fgColor)
                          .withAlpha(highlighted ? 220 : 150),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExtraPill(
    BuildContext context, {
    required String label,
    required String extraType,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: Material(
        color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: isSaving
              ? null
              : () => onSendScoringEvent(
                    eventType: 'EXTRA',
                    eventValue: 1,
                    extraType: extraType,
                  ),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 11),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isDark ? Colors.white24 : const Color(0xFFCBD5E1),
                width: 1.2,
              ),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
                letterSpacing: 0.4,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildKeyAction({
    required String label,
    required IconData icon,
    required Color bgColor,
    required VoidCallback? onPressed,
    Color fgColor = Colors.white,
  }) {
    return Expanded(
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: bgColor,
          foregroundColor: fgColor,
          elevation: 1,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onPressed: onPressed,
        icon: Icon(icon, size: 17),
        label: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.4,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Tactile Scoring Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              context.tr('TAP TO SCORE'),
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: Colors.grey,
                letterSpacing: 0.8,
              ),
            ),
            TextButton.icon(
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: isSaving
                  ? null
                  : () => onSendScoringEvent(
                        eventType: 'DEDUCT_RUN',
                        eventValue: 1,
                      ),
              icon: const Icon(
                Icons.remove_circle_outline_rounded,
                size: 13,
                color: Colors.orange,
              ),
              label: Text(
                context.tr('-1 Run'),
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Colors.orange,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // 2. Bold Tactile 3x2 Run Buttons (Matching Reference Design)
        Row(
          children: [
            _buildTactileRunButton(
              context,
              label: '0',
              sublabel: 'DOT',
              highlighted: true,
              onPressed: () =>
                  onSendScoringEvent(eventType: 'RUN', eventValue: 0),
            ),
            const SizedBox(width: 8),
            _buildTactileRunButton(
              context,
              label: '1',
              sublabel: 'RUN',
              onPressed: () =>
                  onSendScoringEvent(eventType: 'RUN', eventValue: 1),
            ),
            const SizedBox(width: 8),
            _buildTactileRunButton(
              context,
              label: '2',
              sublabel: 'RUNS',
              onPressed: () =>
                  onSendScoringEvent(eventType: 'RUN', eventValue: 2),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _buildTactileRunButton(
              context,
              label: '3',
              sublabel: 'RUNS',
              onPressed: () =>
                  onSendScoringEvent(eventType: 'RUN', eventValue: 3),
            ),
            const SizedBox(width: 8),
            _buildTactileRunButton(
              context,
              label: '4',
              sublabel: 'FOUR',
              onPressed: () =>
                  onSendScoringEvent(eventType: 'FOUR', eventValue: 4),
            ),
            const SizedBox(width: 8),
            _buildTactileRunButton(
              context,
              label: '6',
              sublabel: 'SIX',
              highlighted: true,
              onPressed: () =>
                  onSendScoringEvent(eventType: 'SIX', eventValue: 6),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // 3. Extras Bar
        Text(
          context.tr('EXTRAS'),
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            color: Colors.grey,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _buildExtraPill(context, label: 'WD', extraType: 'WIDE'),
            const SizedBox(width: 8),
            _buildExtraPill(context, label: 'NB', extraType: 'NO_BALL'),
            const SizedBox(width: 8),
            _buildExtraPill(context, label: 'LB', extraType: 'LEG_BYE'),
            const SizedBox(width: 8),
            _buildExtraPill(context, label: 'BYE', extraType: 'BYE'),
          ],
        ),
        const SizedBox(height: 16),

        // 4. Key Actions (Red WICKET / Amber UNDO / Blue DOT BALL / Slate -1 Wicket)
        Text(
          context.tr('KEY ACTIONS'),
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            color: Colors.grey,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _buildKeyAction(
              label: context.tr('WICKET'),
              icon: Icons.sports_cricket_rounded,
              bgColor: const Color(0xFFDC2626),
              onPressed: isSaving ? null : onOpenWicketSheet,
            ),
            const SizedBox(width: 8),
            _buildKeyAction(
              label: context.tr('UNDO'),
              icon: Icons.undo_rounded,
              bgColor: const Color(0xFFF59E0B),
              fgColor: const Color(0xFF0F172A),
              onPressed: isSaving ? null : onUndoLastEvent,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _buildKeyAction(
              label: context.tr('DOT BALL'),
              icon: Icons.radio_button_unchecked_rounded,
              bgColor: const Color(0xFF2563EB),
              onPressed: isSaving
                  ? null
                  : () => onSendScoringEvent(eventType: 'RUN', eventValue: 0),
            ),
            const SizedBox(width: 8),
            _buildKeyAction(
              label: context.tr('-1 WICKET'),
              icon: Icons.remove_circle_outline_rounded,
              bgColor: isDark ? const Color(0xFF334155) : const Color(0xFF475569),
              onPressed: isSaving
                  ? null
                  : () => onSendScoringEvent(
                        eventType: 'DEDUCT_WICKET',
                        eventValue: 1,
                      ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // 5. This Over Timeline
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? Colors.white12 : const Color(0xFFE2E8F0),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    context.tr('THIS OVER'),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: Colors.grey,
                      letterSpacing: 0.6,
                    ),
                  ),
                  GestureDetector(
                    onTap: isSaving ? null : onSyncNow,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.sync_rounded,
                          size: 13,
                          color: AppColors.primaryGreen,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          context.tr('Live Sync'),
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              recentEvents.isEmpty
                  ? Text(
                      context.tr('No balls bowled yet'),
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Colors.grey.shade500,
                      ),
                    )
                  : SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: recentEvents.take(8).map((evt) {
                          final type = (evt['eventType'] ?? '').toString();
                          final val = evt['eventValue'] ?? 0;
                          final meta = evt['metadata'];
                          final extra = meta is Map
                              ? (meta['extraType'] ?? '').toString()
                              : '';
                          final isWicket = type == 'WICKET';
                          final isBoundary = type == 'SIX' || type == 'FOUR';
                          final text = isWicket
                              ? 'W'
                              : extra == 'WIDE'
                                  ? 'WD'
                                  : extra == 'NO_BALL'
                                      ? 'NB'
                                      : extra == 'LEG_BYE'
                                          ? 'LB'
                                          : extra == 'BYE'
                                              ? 'B'
                                              : '$val';

                          return Container(
                            margin: const EdgeInsets.only(right: 8),
                            width: 34,
                            height: 34,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isWicket
                                  ? const Color(0xFFDC2626)
                                  : isBoundary
                                      ? const Color(0xFF16A34A)
                                      : AppColors.primary,
                            ),
                            child: Text(
                              text,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 10.5,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 6. Ball-by-Ball / Scorecard / Declare Winner
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onOpenBallByBall,
                icon: const Icon(Icons.format_list_bulleted_rounded, size: 15),
                label: Text(
                  context.tr('Ball-by-Ball'),
                  style: const TextStyle(fontSize: 11.5),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onOpenFullScorecard,
                icon: const Icon(Icons.bar_chart_rounded, size: 15),
                label: Text(
                  context.tr('Scorecard'),
                  style: const TextStyle(fontSize: 11.5),
                ),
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
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: onOpenDeclareWinner,
            icon: const Icon(Icons.emoji_events_rounded, size: 17),
            label: Text(
              context.tr('🏆 DECLARE WINNER / END MATCH'),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.4,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
