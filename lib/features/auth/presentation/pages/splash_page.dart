import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../providers/auth_notifier.dart';

import '../../../../core/localization/app_localizations.dart';
class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> {
  VideoPlayerController? _controller;
  bool _isVideoInitialized = false;
  bool _isDisposed = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(authNotifierProvider.notifier).checkAuthStatus();
    });

    if (!kIsWeb) {
      _initVideo();
    }
  }

  Future<void> _initVideo() async {
    try {
      final controller = VideoPlayerController.asset('assets/videos/splash_intro.mp4');
      if (_isDisposed || !mounted) {
        controller.dispose();
        return;
      }
      _controller = controller;
      await controller.initialize();
      if (_isDisposed || !mounted) {
        await controller.dispose();
        return;
      }
      if (controller.value.isInitialized) {
        await controller.setVolume(0.0); // Voice muted as requested
        await controller.setLooping(true);
        if (_isDisposed || !mounted) {
          await controller.dispose();
          return;
        }
        await controller.play();
        if (mounted && !_isDisposed) {
          setState(() {
            _isVideoInitialized = true;
          });
        } else {
          await controller.dispose();
        }
      }
    } catch (err) {
      debugPrint('Splash video initialization error handled: $err');
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    final c = _controller;
    _controller = null;
    if (c != null) {
      c.pause();
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Background Fullscreen Muted Video Player
          if (_isVideoInitialized &&
              _controller != null &&
              _controller!.value.isInitialized &&
              _controller!.value.size.width > 0 &&
              _controller!.value.size.height > 0)
            SizedBox.expand(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: _controller!.value.size.width,
                  height: _controller!.value.size.height,
                  child: VideoPlayer(_controller!),
                ),
              ),
            )
          else
            Container(color: AppColors.darkBackground),

          // Dark Overlay Gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withAlpha(120),
                  Colors.black.withAlpha(180),
                ],
              ),
            ),
          ),

          // PlayXera Brand & Loading Indicator Overlay
          SafeArea(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(),
                  Image.asset(
                    'assets/images/playxera_logo.png',
                    height: 90,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Container(
                      padding: AppSpacing.insetAllLg,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withAlpha(50),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.sports_rounded,
                        size: 72,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  AppSpacing.gapLg,
                  Text(
                    'PLAYXERA',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                          letterSpacing: 3.0,
                          color: Colors.white,
                        ),
                  ),
                  AppSpacing.gapXs,
                  Text(
                    context.tr('India\'s Sports Super Ecosystem'),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: Colors.white.withAlpha(200),
                          letterSpacing: 1.2,
                        ),
                  ),
                  const Spacer(),
                  const SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
