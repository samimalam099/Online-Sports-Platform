import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/providers/core_providers.dart';
import 'onboarding_assets.dart';

class OnboardingStepData {
  final IconData icon;
  final String title;
  final String subtitle;
  final Uint8List imageBytes;
  final String assetPath;

  const OnboardingStepData({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.imageBytes,
    required this.assetPath,
  });
}

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static final List<OnboardingStepData> _steps = [
    OnboardingStepData(
      icon: Icons.sports_score_rounded,
      title: 'Find Your Game',
      subtitle:
          'Discover nearby grounds, courts, academies and matches across India tailored to your preferred sports.',
      imageBytes: OnboardingImageAssets.slide1Bytes,
      assetPath: 'assets/images/onboarding_1.png',
    ),
    OnboardingStepData(
      icon: Icons.emoji_events_rounded,
      title: 'Join & Host Tournaments',
      subtitle:
          'Register your team, participate in local leagues, view live match scores, and track tournament standings.',
      imageBytes: OnboardingImageAssets.slide2Bytes,
      assetPath: 'assets/images/onboarding_2.png',
    ),
    OnboardingStepData(
      icon: Icons.sports_tennis_rounded,
      title: 'Book Grounds & Academies',
      subtitle:
          'Easily reserve verified venues, connect with certified coaches, and level up your game with PlayXera.',
      imageBytes: OnboardingImageAssets.slide3Bytes,
      assetPath: 'assets/images/onboarding_3.png',
    ),
  ];

  Future<void> _completeOnboarding() async {
    final storage = ref.read(storageServiceProvider);
    await storage.setBool(AppConstants.onboardingCompletedKey, true);
    if (mounted) {
      context.go(AppRoutes.login);
    }
  }

  void _nextPage() {
    if (_currentPage < _steps.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _currentPage == _steps.length - 1;

    return Scaffold(
      backgroundColor: const Color(0xFFEBF1F5),
      body: SafeArea(
        child: Column(
          children: [
            // Top Action Bar with Skip
            Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              alignment: Alignment.centerRight,
              child: !isLast
                  ? TextButton(
                      onPressed: _completeOnboarding,
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFF0E395B),
                      ),
                      child: const Text(
                        'Skip',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),

            // Onboarding Card Carousel
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _steps.length,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                itemBuilder: (context, index) {
                  final step = _steps[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: 9 / 17,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(32),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.12),
                                blurRadius: 24,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(32),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                // Full Background Image
                                Image.memory(
                                  step.imageBytes,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  height: double.infinity,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Image.asset(
                                      step.assetPath,
                                      fit: BoxFit.cover,
                                      width: double.infinity,
                                      height: double.infinity,
                                    );
                                  },
                                ),

                                // Top Content Overlay (Icon Badge, Title, Subtitle)
                                Positioned(
                                  top: 0,
                                  left: 0,
                                  right: 0,
                                  child: Container(
                                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Colors.white.withOpacity(0.96),
                                          Colors.white.withOpacity(0.85),
                                          Colors.white.withOpacity(0.0),
                                        ],
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        stops: const [0.0, 0.65, 1.0],
                                      ),
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        // Oval Icon Badge
                                        Container(
                                          width: 84,
                                          height: 48,
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFD6E8F7),
                                            borderRadius: BorderRadius.circular(24),
                                          ),
                                          child: Icon(
                                            step.icon,
                                            size: 28,
                                            color: const Color(0xFF0E395B),
                                          ),
                                        ),
                                        const SizedBox(height: 14),

                                        // Title Header
                                        Text(
                                          step.title,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            fontSize: 22,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF0E395B),
                                            letterSpacing: -0.2,
                                          ),
                                        ),
                                        const SizedBox(height: 8),

                                        // Subtitle Body
                                        Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 10),
                                          child: Text(
                                            step.subtitle,
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              height: 1.4,
                                              color: Color(0xFF4A6572),
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                // Bottom Overlay (Page Indicator Dots & Next Pill Button)
                                Positioned(
                                  bottom: 0,
                                  left: 0,
                                  right: 0,
                                  child: Container(
                                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Colors.white.withOpacity(0.0),
                                          Colors.white.withOpacity(0.75),
                                          Colors.white.withOpacity(0.95),
                                        ],
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                      ),
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        // Dots Indicator (Pill for active, Circle for inactive)
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: List.generate(_steps.length, (i) {
                                            final isActive = i == _currentPage;
                                            return AnimatedContainer(
                                              duration: const Duration(milliseconds: 250),
                                              margin: const EdgeInsets.symmetric(horizontal: 3),
                                              width: isActive ? 22 : 7,
                                              height: 7,
                                              decoration: BoxDecoration(
                                                color: isActive
                                                    ? const Color(0xFF0E395B)
                                                    : const Color(0xFFB0BEC5),
                                                borderRadius: BorderRadius.circular(4),
                                              ),
                                            );
                                          }),
                                        ),
                                        const SizedBox(height: 16),

                                        // Rounded Dark Blue Pill Button
                                        SizedBox(
                                          width: double.infinity,
                                          height: 48,
                                          child: ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: const Color(0xFF0E395B),
                                              foregroundColor: Colors.white,
                                              elevation: 2,
                                              shape: const StadiumBorder(),
                                            ),
                                            onPressed: _nextPage,
                                            child: Text(
                                              isLast ? 'Get Started' : 'Next',
                                              style: const TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.bold,
                                                letterSpacing: 0.3,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
