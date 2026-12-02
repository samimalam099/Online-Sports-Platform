import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/services/voice_assistant_service.dart';
import '../providers/ai_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class AiVoicePage extends ConsumerStatefulWidget {
  const AiVoicePage({super.key});

  @override
  ConsumerState<AiVoicePage> createState() => _AiVoicePageState();
}

class _AiVoicePageState extends ConsumerState<AiVoicePage> {
  VoiceState _currentState = VoiceState.idle;
  String _transcript = '';
  String _aiResponse = '';

  @override
  Widget build(BuildContext context) {
    final voiceService = ref.watch(voiceAssistantServiceProvider);

    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(context.tr('Voice AI Assistant'),
            style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: AppSpacing.insetAllLg,
        child: Column(
          children: [
            const Spacer(),
            // Animated Pulse Mic Container
            GestureDetector(
              onTap: () async {
                if (_currentState == VoiceState.idle) {
                  setState(() {
                    _currentState = VoiceState.listening;
                    _transcript = 'Listening...';
                  });
                  await voiceService.startListening(
                    onTranscript: (text) {
                      setState(() {
                        _transcript = text;
                        _currentState = VoiceState.processing;
                        _aiResponse =
                            'Found 3 verified badminton courts near you in Jaipur under ₹500.';
                      });
                    },
                    onError: (err) {
                      setState(() {
                        _currentState = VoiceState.error;
                        _transcript = 'Error: $err';
                      });
                    },
                  );
                } else {
                  await voiceService.stopListening();
                  setState(() {
                    _currentState = VoiceState.idle;
                  });
                }
              },
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.white.withAlpha(80),
                      blurRadius: 30,
                      spreadRadius: 10,
                    ),
                  ],
                ),
                child: Icon(
                  _currentState == VoiceState.listening
                      ? Icons.graphic_eq_rounded
                      : Icons.mic_rounded,
                  size: 56,
                  color: AppColors.primary,
                ),
              ),
            ),
            AppSpacing.gapLg,
            Text(
              _currentState.name.toUpperCase(),
              style: AppTypography.subtitle1.copyWith(
                color: Colors.white70,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
            AppSpacing.gapLg,
            if (_transcript.isNotEmpty)
              Card(
                color: Colors.white12,
                child: Padding(
                  padding: AppSpacing.insetAllLg,
                  child: Text(
                    '"$_transcript"',
                    style: AppTypography.heading3.copyWith(color: Colors.white),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            AppSpacing.gapLg,
            if (_aiResponse.isNotEmpty)
              Card(
                color: Colors.white,
                child: Padding(
                  padding: AppSpacing.insetAllLg,
                  child: Column(
                    children: [
                      const Icon(Icons.auto_awesome_rounded,
                          color: AppColors.primary),
                      AppSpacing.gapSm,
                      Text(
                        _aiResponse,
                        style: AppTypography.subtitle1
                            .copyWith(color: Colors.black87),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            const Spacer(),
            // Suggested Voice Prompts
            Wrap(
              spacing: 8,
              children: [
                ActionChip(
                  label: Text(context.tr('Find badminton courts')),
                  onPressed: () {
                    setState(() {
                      _transcript = 'Find badminton courts near me under ₹500';
                      _aiResponse =
                          'Found Sawai Mansingh Arena with open morning slots.';
                    });
                  },
                ),
                ActionChip(
                  label: Text(context.tr('My training progress')),
                  onPressed: () {
                    setState(() {
                      _transcript = 'Show my tennis training progress';
                      _aiResponse =
                          'Your backhand accuracy improved by 14% this month.';
                    });
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
