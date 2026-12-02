import 'package:flutter/material.dart';

import '../../../../../core/localization/app_localizations.dart';
class CricketWicketSheet {
  static void openWicketSheet({
    required BuildContext context,
    required Map<String, dynamic>? striker,
    required Map<String, dynamic>? nonStriker,
    required Map<String, dynamic>? bowler,
    required void Function({
      required bool isStrikerDismissed,
      required String dismissedName,
      required String? dismissedBatterId,
      required String wicketType,
      required String bowlerName,
      required String bowlerId,
      required String fielder,
    }) onConfirmWicket,
  }) {
    String selectedDismissed = striker?['name'] ?? 'Striker';
    bool isStrikerDismissed = true;
    String wicketType = 'Bowled';
    final fielderController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 16,
                right: 16,
                top: 16,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.red.withAlpha(25),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.cancel_rounded,
                              color: Colors.red, size: 20),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          context.tr('WICKET / DISMISSAL FLOW'),
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: Colors.red),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // 1. Who got out?
                    Text(context.tr('1. Which batter got out? (Kaun Out Hua):'),
                        style: TextStyle(
                            fontSize: 12.5, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: Text(
                              'Striker: ${striker?['name'] ?? "Striker"}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            selected: isStrikerDismissed,
                            selectedColor: Colors.red.withAlpha(35),
                            onSelected: (val) {
                              setSheetState(() {
                                isStrikerDismissed = true;
                                selectedDismissed =
                                    striker?['name'] ?? 'Striker';
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ChoiceChip(
                            label: Text(
                              'Non-Striker: ${nonStriker?['name'] ?? "Non-Striker"}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            selected: !isStrikerDismissed,
                            selectedColor: Colors.red.withAlpha(35),
                            onSelected: (val) {
                              setSheetState(() {
                                isStrikerDismissed = false;
                                selectedDismissed =
                                    nonStriker?['name'] ?? 'Non-Striker';
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // 2. Wicket Type
                    Text(context.tr('2. Dismissal Type (Out Ka Type):'),
                        style: TextStyle(
                            fontSize: 12.5, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        'Bowled',
                        'Caught',
                        'LBW',
                        'Run Out',
                        'Stumped',
                        'Hit Wicket',
                        'Retired Out'
                      ].map((type) {
                        final isSel = wicketType == type;
                        return ChoiceChip(
                          label: Text(type,
                              style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: isSel
                                      ? FontWeight.bold
                                      : FontWeight.normal)),
                          selected: isSel,
                          selectedColor: Colors.red.withAlpha(35),
                          onSelected: (val) =>
                              setSheetState(() => wicketType = type),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),

                    // 3. Fielder / Helper info for Caught, Run Out, Stumped
                    if (wicketType == 'Caught' ||
                        wicketType == 'Run Out' ||
                        wicketType == 'Stumped') ...[
                      Text(
                        wicketType == 'Caught'
                            ? context.tr('3. Catch Taken By (Fielder):')
                            : wicketType == 'Run Out'
                                ? context.tr('3. Run Out Executed By (Fielder):')
                                : context.tr('3. Stumped By (Wicket Keeper):'),
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: fielderController,
                        decoration: InputDecoration(
                          hintText: context.tr('Enter fielder or keeper name...'),
                          prefixIcon: const Icon(Icons.sports_handball_rounded,
                              size: 18),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10)),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],

                    // 4. Confirm Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () {
                          Navigator.pop(ctx);
                          final dismissedBatterId = isStrikerDismissed
                              ? (striker != null
                                  ? striker['id']?.toString()
                                  : null)
                              : (nonStriker != null
                                  ? nonStriker['id']?.toString()
                                  : null);
                          final dismissedName = selectedDismissed;
                          final fielder = fielderController.text.trim();

                          onConfirmWicket(
                            isStrikerDismissed: isStrikerDismissed,
                            dismissedName: dismissedName,
                            dismissedBatterId: dismissedBatterId,
                            wicketType: wicketType,
                            bowlerName: bowler?['name'] ?? '',
                            bowlerId: bowler?['id']?.toString() ?? '',
                            fielder: fielder,
                          );
                        },
                        icon: const Icon(Icons.check_circle_outline_rounded),
                        label: Text(
                          context.tr('Confirm Wicket ({selectedDismissed} Out)', {'selectedDismissed': '$selectedDismissed'}),
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 13.5),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
