import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/ai_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class AiConversationHistoryPage extends ConsumerWidget {
  const AiConversationHistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(aiConversationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('AI Chat History')),
      ),
      body: historyAsync.when(
        data: (conversations) {
          if (conversations.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.history_rounded,
                      size: 64, color: AppColors.lightTextMuted),
                  AppSpacing.gapMd,
                  Text(context.tr('No previous chat history found.'),
                      style: AppTypography.h3),
                  AppSpacing.gapSm,
                  Text(
                    context.tr('Start a new chat to ask questions about sports!'),
                    style: AppTypography.caption,
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: AppSpacing.insetAllMd,
            itemCount: conversations.length,
            separatorBuilder: (_, __) => const Divider(),
            itemBuilder: (context, index) {
              final conv = conversations[index];
              return ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.primary,
                  child: Icon(Icons.chat_bubble_outline_rounded,
                      color: Colors.white, size: 20),
                ),
                title: Text(conv.title, style: AppTypography.h3),
                subtitle: Text(
                  context.tr('Messages: {length} • {substring}', {'length': '${conv.messages.length}', 'substring': '${conv.updatedAt.toString().substring(0, 16)}'}),
                  style: AppTypography.caption,
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline_rounded,
                      color: AppColors.error),
                  onPressed: () async {
                    await ref
                        .read(aiAssistantRepositoryProvider)
                        .deleteConversation(conv.id);
                    ref.invalidate(aiConversationsProvider);
                  },
                ),
                onTap: () {
                  ref.read(activeConversationIdProvider.notifier).state =
                      conv.id;
                  Navigator.pop(context);
                },
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(context.tr('Error loading history: {err}', {'err': '$err'}))),
      ),
    );
  }
}
