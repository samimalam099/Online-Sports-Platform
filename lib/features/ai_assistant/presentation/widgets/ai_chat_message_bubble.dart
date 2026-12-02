import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/ai_action.dart';
import '../../domain/entities/ai_enums.dart';
import '../../domain/entities/ai_message.dart';
import '../providers/ai_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class AiChatMessageBubble extends ConsumerWidget {
  final AiMessage message;

  const AiChatMessageBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isUser = message.role == AiRole.user;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
      child: Column(
        crossAxisAlignment:
            isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          // Role header & avatar
          Row(
            mainAxisAlignment:
                isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
            children: [
              if (!isUser) ...[
                const CircleAvatar(
                  radius: 14,
                  backgroundColor: AppColors.primary,
                  child: Icon(Icons.smart_toy_rounded,
                      size: 16, color: Colors.white),
                ),
                AppSpacing.gapXs,
                Text(
                  context.tr('Sports AI'),
                  style: AppTypography.caption.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const Spacer(),
                // Text To Speech Speak Button
                IconButton(
                  icon: const Icon(Icons.volume_up_rounded, size: 18),
                  onPressed: () {
                    ref
                        .read(textToSpeechRepositoryProvider)
                        .speak(message.content);
                  },
                ),
              ],
              if (isUser) ...[
                Text(
                  context.tr('You'),
                  style: AppTypography.caption
                      .copyWith(color: AppColors.lightTextMuted),
                ),
                AppSpacing.gapXs,
                const CircleAvatar(
                  radius: 14,
                  backgroundColor: Colors.grey,
                  child:
                      Icon(Icons.person_rounded, size: 16, color: Colors.white),
                ),
              ],
            ],
          ),
          AppSpacing.gapXs,

          // Message Container
          Container(
            padding: AppSpacing.insetAllMd,
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.82,
            ),
            decoration: BoxDecoration(
              color: isUser
                  ? AppColors.primary
                  : Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(16).copyWith(
                bottomRight: isUser ? Radius.zero : const Radius.circular(16),
                bottomLeft: isUser ? const Radius.circular(16) : Radius.zero,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(10),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message.content,
                  style: TextStyle(
                    fontSize: 14,
                    color: isUser ? Colors.white : null,
                  ),
                ),
                if (message.isStreaming) ...[
                  AppSpacing.gapXs,
                  const LinearProgressIndicator(minHeight: 2),
                ],
              ],
            ),
          ),

          // Citations Badge
          if (!isUser && message.citations.isNotEmpty) ...[
            AppSpacing.gapXs,
            Wrap(
              spacing: 6,
              children: message.citations.map((c) {
                return Chip(
                  avatar: const Icon(Icons.info_outline_rounded,
                      size: 12, color: AppColors.primary),
                  label: Text(
                    c.source,
                    style: const TextStyle(fontSize: 10),
                  ),
                  visualDensity: VisualDensity.compact,
                );
              }).toList(),
            ),
          ],

          // Search Results Rich Cards
          if (!isUser && message.searchResults.isNotEmpty) ...[
            AppSpacing.gapSm,
            SizedBox(
              height: 240,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: message.searchResults.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final res = message.searchResults[index];
                  return SizedBox(
                    width: 280,
                    child: _buildRichCard(context, res),
                  );
                },
              ),
            ),
          ],

          // Action Buttons / Confirmation-Gated Actions
          if (!isUser && message.actions.isNotEmpty) ...[
            AppSpacing.gapSm,
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: message.actions.map((act) {
                if (act.requiresConfirmation) {
                  return ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber.shade800,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.verified_user_rounded, size: 16),
                    label: Text(context.tr('Confirm Booking: {title}', {'title': '${act.title}'})),
                    onPressed: () => _handleAction(context, act),
                  );
                }
                return OutlinedButton.icon(
                  icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                  label: Text(act.title),
                  onPressed: () => _handleAction(context, act),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRichCard(BuildContext context, AiSearchResult res) {
    IconData icon;
    Color iconColor;

    switch (res.type) {
      case AiSearchResultType.academy:
        icon = Icons.school_rounded;
        iconColor = AppColors.primary;
        break;
      case AiSearchResultType.venue:
        icon = Icons.sports_tennis_rounded;
        iconColor = Colors.green;
        break;
      case AiSearchResultType.coach:
        icon = Icons.sports_rounded;
        iconColor = Colors.orange;
        break;
      case AiSearchResultType.tournament:
        icon = Icons.emoji_events_rounded;
        iconColor = Colors.amber.shade800;
        break;
      case AiSearchResultType.match:
        icon = Icons.stadium_rounded;
        iconColor = Colors.purple;
        break;
      case AiSearchResultType.knowledge:
      default:
        icon = Icons.auto_stories_rounded;
        iconColor = Colors.blue;
        break;
    }

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: AppSpacing.insetAllMd,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: iconColor.withAlpha(30),
                  child: Icon(icon, size: 18, color: iconColor),
                ),
                AppSpacing.gapSm,
                Expanded(
                  child: Text(
                    res.title,
                    style: AppTypography.h3,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            AppSpacing.gapSm,
            Text(
              res.subtitle,
              style: AppTypography.caption,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (res.priceText != null)
                  Text(
                    res.priceText!,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: iconColor,
                    ),
                  ),
                if (res.ratingText != null)
                  Text(
                    res.ratingText!,
                    style: const TextStyle(fontSize: 12),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _handleAction(BuildContext context, AiAction act) {
    switch (act.type) {
      case AiActionType.viewAcademy:
        final id = act.payload['academyId'] ?? '';
        context.push('/academy/$id');
        break;
      case AiActionType.viewVenue:
        final id = act.payload['venueId'] ?? '';
        context.push('/ground/$id');
        break;
      case AiActionType.viewCoach:
        final id = act.payload['coachId'] ?? '';
        context.push('/coach/$id');
        break;
      case AiActionType.viewMatch:
        final id = act.payload['matchId'] ?? '';
        context.push('/match/$id');
        break;
      case AiActionType.viewTournament:
        final id = act.payload['tournamentId'] ?? '';
        context.push('/tournament/$id');
        break;
      case AiActionType.startBooking:
        final id = act.payload['venueId'] ?? '';
        context.push('/ground/$id/book');
        break;
      case AiActionType.startJoinAcademy:
        final id = act.payload['academyId'] ?? '';
        context.push('/academy/$id/join');
        break;
      case AiActionType.startTournamentRegister:
        final id = act.payload['tournamentId'] ?? '';
        context.push('/tournament/$id/register');
        break;
    }
  }
}
