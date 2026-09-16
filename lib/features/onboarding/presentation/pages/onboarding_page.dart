import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/providers/core_providers.dart';

class OnboardingStepData {
  final String title;
  final String description;
  final IconData icon;
  final String imagePath;

  const OnboardingStepData({
    required this.title,
    required this.description,
    required this.icon,
    required this.imagePath,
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

  static const List<OnboardingStepData> _steps = [
    OnboardingStepData(
      title: 'Find Your Game',
      description:
          'Discover nearby grounds, courts, academies and matches across India tailored to your preferred sports.',
      icon: Icons.flag_rounded,
      imagePath: 'assets/images/onboarding_1.png',
    ),
    OnboardingStepData(
      title: 'Find Academies, Coaches & Grounds',
      description:
          'Book indoor/outdoor sports courts, hire certified coaches and join top-rated sports academies easily.',
      icon: Icons.stadium_rounded,
      imagePath: 'assets/images/onboarding_2.png',
    ),
    OnboardingStepData(
      title: 'Play, Compete & Improve',
      description:
          'Track your player sports profile, participate in local tournaments and level up your game with AI.',
      icon: Icons.emoji_events_rounded,
      imagePath: 'assets/images/onboarding_3.png',
    ),
  ];

  Future<void> _completeOnboarding() async {
    final storage = ref.read(storageServiceProvider);
    await storage.setBool(AppConstants.onboardingCompletedKey, true);
    if (mounted) {
      context.go(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _currentPage == _steps.length - 1;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F9),
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar with Skip Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (!isLast)
                    TextButton(
                      onPressed: _completeOnboarding,
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFF0F3959),
                      ),
                      child: const Text(
                        'Skip',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  else
                    const SizedBox(height: 36),
                ],
              ),
            ),
            // Centered Responsive Card Slider with exact 9:16 ratio
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _steps.length,
                    onPageChanged: (index) {
                      setState(() => _currentPage = index);
                    },
                    itemBuilder: (context, index) {
                      final step = _steps[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        child: Center(
                          child: AspectRatio(
                            aspectRatio: 9 / 16,
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.12),
                                    blurRadius: 24,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(24),
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    // Perfect Fit Image (No Cropping / No Distortion)
                                    Image.asset(
                                      step.imagePath,
                                      fit: BoxFit.contain,
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                        return Center(
                                          child: Icon(
                                            step.icon,
                                            size: 80,
                                            color: AppColors.primary,
                                          ),
                                        );
                                      },
                                    ),
                                    // Tappable Action Button Overlay at Bottom of Card
                                    Positioned(
                                      left: 16,
                                      right: 16,
                                      bottom: 12,
                                      height: 52,
                                      child: Material(
                                        color: Colors.transparent,
                                        child: InkWell(
                                          borderRadius:
                                              BorderRadius.circular(26),
                                          onTap: () {
                                            if (isLast) {
                                              _completeOnboarding();
                                            } else {
                                              _pageController.nextPage(
                                                duration: const Duration(
                                                    milliseconds: 300),
                                                curve: Curves.easeIn,
                                              );
                                            }
                                          },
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
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
