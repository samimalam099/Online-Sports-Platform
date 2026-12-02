import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';

import '../../../../core/localization/app_localizations.dart';
class VideoPlayerPreviewWidget extends StatefulWidget {
  final String fileName;
  final double durationSeconds;
  final int sizeBytes;
  final VoidCallback? onPlayTap;

  const VideoPlayerPreviewWidget({
    super.key,
    required this.fileName,
    required this.durationSeconds,
    required this.sizeBytes,
    this.onPlayTap,
  });

  @override
  State<VideoPlayerPreviewWidget> createState() =>
      _VideoPlayerPreviewWidgetState();
}

class _VideoPlayerPreviewWidgetState extends State<VideoPlayerPreviewWidget> {
  bool _isPlaying = false;
  double _currentPosition = 0.0;

  @override
  Widget build(BuildContext context) {
    final sizeMb = (widget.sizeBytes / (1024 * 1024)).toStringAsFixed(1);

    return Container(
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          // Video Display Box with Play Overlay
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  color: Colors.grey.shade900,
                  child: Center(
                    child: Icon(
                      Icons.movie_creation_rounded,
                      size: 64,
                      color: Colors.white.withAlpha(80),
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _isPlaying = !_isPlaying;
                    });
                    if (widget.onPlayTap != null) widget.onPlayTap!();
                  },
                  child: CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.primary.withAlpha(200),
                    child: Icon(
                      _isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      size: 36,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Player Controls & Progress Bar
          Padding(
            padding: AppSpacing.insetAllMd,
            child: Column(
              children: [
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 4,
                    thumbShape:
                        const RoundSliderThumbShape(enabledThumbRadius: 6),
                  ),
                  child: Slider(
                    value: _currentPosition,
                    max: widget.durationSeconds > 0
                        ? widget.durationSeconds
                        : 1.0,
                    activeColor: AppColors.primary,
                    inactiveColor: Colors.grey.shade800,
                    onChanged: (val) {
                      setState(() {
                        _currentPosition = val;
                      });
                    },
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${_currentPosition.toStringAsFixed(1)}s / ${widget.durationSeconds.toStringAsFixed(1)}s',
                      style:
                          AppTypography.caption.copyWith(color: Colors.white70),
                    ),
                    Text(
                      context.tr('{sizeMb} MB', {'sizeMb': '$sizeMb'}),
                      style:
                          AppTypography.caption.copyWith(color: Colors.white70),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
