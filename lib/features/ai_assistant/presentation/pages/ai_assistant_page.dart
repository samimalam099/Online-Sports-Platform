import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/ai_providers.dart';
import '../widgets/ai_chat_message_bubble.dart';
import '../widgets/ai_voice_modal_sheet.dart';

import '../../../../core/localization/app_localizations.dart';
class AiAssistantPage extends ConsumerStatefulWidget {
  const AiAssistantPage({super.key});

  @override
  ConsumerState<AiAssistantPage> createState() => _AiAssistantPageState();
}

class _AiAssistantPageState extends ConsumerState<AiAssistantPage> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<String> _sampleQueries = [
    'Find cricket academies near me',
    'Show badminton courts under ₹500',
    'Which cricket academies are open in Jaipur?',
    'Find a tennis coach with 5+ years experience',
    'Which matches are happening this weekend?',
    'Find tournaments near Jaipur',
    'What is the difference between a tennis court and a badminton court?',
    'Which sport is suitable for beginners?',
  ];

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _submitText(String text) {
    if (text.trim().isEmpty) return;
    final activeId = ref.read(activeConversationIdProvider);
    ref
        .read(aiChatNotifierProvider(activeId).notifier)
        .sendMessage(text.trim());
    _textController.clear();
    _scrollToBottom();
  }

  void _openVoiceSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return AiVoiceModalSheet(
          onSpeechRecognized: (text) {
            _submitText(text);
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeId = ref.watch(activeConversationIdProvider);
    final chatState = ref.watch(aiChatNotifierProvider(activeId));

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.primary,
              child:
                  Icon(Icons.smart_toy_rounded, size: 18, color: Colors.white),
            ),
            AppSpacing.gapSm,
            Flexible(
              child: Text(
                context.tr('Sports AI Assistant'),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history_rounded),
            tooltip: context.tr('Chat History'),
            onPressed: () => context.push('/ai-history'),
          ),
          IconButton(
            icon: const Icon(Icons.cleaning_services_rounded),
            tooltip: context.tr('Clear Chat'),
            onPressed: () {
              ref.read(aiChatNotifierProvider(activeId).notifier).clearChat();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Chat Messages List
          Expanded(
            child: chatState.when(
              data: (messages) {
                if (messages.isEmpty) {
                  return SingleChildScrollView(
                    padding: AppSpacing.insetAllLg,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AppSpacing.gapLg,
                        const CircleAvatar(
                          radius: 36,
                          backgroundColor: AppColors.primary,
                          child: Icon(Icons.smart_toy_rounded,
                              size: 40, color: Colors.white),
                        ),
                        AppSpacing.gapMd,
                        Text(context.tr('🤖 Sports AI'), style: AppTypography.h1),
                        AppSpacing.gapXs,
                        Text(
                          context.tr('Ask me anything about sports, grounds, coaches, academies, live matches, or tournaments.'),
                          style: AppTypography.caption,
                          textAlign: TextAlign.center,
                        ),
                        AppSpacing.gapLg,

                        // Voice Trigger Callout
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 24, vertical: 12),
                            shape: const StadiumBorder(),
                          ),
                          icon: const Icon(Icons.mic_rounded),
                          label: Text(context.tr('🎤 Speak Your Question')),
                          onPressed: _openVoiceSheet,
                        ),
                        AppSpacing.gapXl,

                        // Suggested Queries Chips
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(context.tr('Sample Questions to Try:'),
                              style: AppTypography.h3),
                        ),
                        AppSpacing.gapSm,
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _sampleQueries.map((query) {
                            return ActionChip(
                              avatar:
                                  const Icon(Icons.search_rounded, size: 14),
                              label: Text(query,
                                  style: const TextStyle(fontSize: 12)),
                              onPressed: () => _submitText(query),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  controller: _scrollController,
                  padding: AppSpacing.insetAllSm,
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    return AiChatMessageBubble(message: messages[index]);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) =>
                  Center(child: Text(context.tr('Error loading chat: {err}', {'err': '$err'}))),
            ),
          ),

          // Bottom Input Bar
          Container(
            padding: const EdgeInsets.all(8.0),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              border: Border(
                top: BorderSide(color: Colors.grey.withAlpha(40)),
              ),
            ),
            child: SafeArea(
              child: Row(
                children: [
                  IconButton(
                    icon:
                        const Icon(Icons.mic_rounded, color: AppColors.primary),
                    onPressed: _openVoiceSheet,
                  ),
                  Expanded(
                    child: TextField(
                      controller: _textController,
                      textInputAction: TextInputAction.send,
                      onSubmitted: _submitText,
                      decoration: InputDecoration(
                        hintText: context.tr('Type your question...'),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 12),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.send_rounded,
                        color: AppColors.primary),
                    onPressed: () => _submitText(_textController.text),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
