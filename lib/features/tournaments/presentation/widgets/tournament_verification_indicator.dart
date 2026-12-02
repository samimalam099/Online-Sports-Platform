import 'package:flutter/material.dart';
import '../../domain/entities/tournament_enums.dart';

import '../../../../core/localization/app_localizations.dart';
class TournamentVerificationIndicator extends StatelessWidget {
  final TournamentVerificationStatus status;

  const TournamentVerificationIndicator({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    if (status != TournamentVerificationStatus.verified) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade300),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.verified, size: 14, color: Colors.blue.shade700),
          const SizedBox(width: 4),
          Text(
            context.tr('Official Verified'),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade800,
            ),
          ),
        ],
      ),
    );
  }
}
