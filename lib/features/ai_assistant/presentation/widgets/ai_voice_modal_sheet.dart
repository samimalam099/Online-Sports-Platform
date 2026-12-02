import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/ai_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class AiVoiceModalSheet extends ConsumerStatefulWidget {
  final Function(String text) onSpeechRecognized;

  const AiVoiceModalSheet({super.key, required this.onSpeechRecognized});

  @override
  ConsumerState<AiVoiceModalSheet> createState() => _AiVoiceModalSheetState();
}

class _AiVoiceModalSheetState extends ConsumerState<AiVoiceModalSheet> {
  String _recognizedText = '';
  StreamSubscription<String>? _sub;

  @override
  void initState() {
    super.initState();
    _startVoiceRecognition();
  }

  Future<void> _startVoiceRecognition() async {
    final stream = await ref.read(voiceInputProvider.notifier).startListening();
    if (stream != null) {
      _sub = stream.listen((text) {
        if (mounted) {
          setState(() {
            _recognizedText = text;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.insetAllLg,
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: const BoxDecoration(
              color: Colors.grey,
              borderRadius: BorderRadius.all(Radius.circular(2)),
            ),
          ),
          AppSpacing.gapLg,
          Text(context.tr('Voice Assistant'), style: AppTypography.h2),
          AppSpacing.gapSm,
          Text(
            _recognizedText.isEmpty
                ? context.tr('Listening... Speak your sports question now.')
                : _recognizedText,
            style: AppTypography.h3.copyWith(
              color: _recognizedText.isEmpty
                  ? AppColors.lightTextMuted
                  : AppColors.primary,
            ),
            textAlign: TextAlign.center,
          ),
          AppSpacing.gapLg,

          // Pulse Microphone Circle
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary.withAlpha(30),
              border: Border.all(color: AppColors.primary, width: 2),
            ),
            child: const Icon(
              Icons.mic_rounded,
              size: 48,
              color: AppColors.primary,
            ),
          ),
          AppSpacing.gapLg,

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              OutlinedButton(
                onPressed: () {
                  ref.read(voiceInputProvider.notifier).stopListening();
                  Navigator.pop(context);
                },
                child: Text(context.tr('Cancel')),
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.send_rounded, size: 16),
                label: Text(context.tr('Send Question')),
                onPressed: _recognizedText.trim().isEmpty
                    ? null
                    : () {
                        ref.read(voiceInputProvider.notifier).stopListening();
                        widget.onSpeechRecognized(_recognizedText.trim());
                        Navigator.pop(context);
                      },
              ),
            ],
          ),
          AppSpacing.gapMd,
        ],
      ),
    );
  }
}
