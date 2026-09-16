import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/widgets/app_button.dart';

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
      imagePath: 'assets/images/onboarding_1.jpg',
    ),
    OnboardingStepData(
      title: 'Find Academies, Coaches & Grounds',
      description:
          'Book indoor/outdoor sports courts, hire certified coaches and join top-rated sports academies easily.',
      icon: Icons.stadium_rounded,
      imagePath: 'assets/images/onboarding_2.jpg',
    ),
    OnboardingStepData(
      title: 'Play, Compete & Improve',
      description:
          'Track your player sports profile, participate in local tournaments and level up your game with AI.',
      icon: Icons.emoji_events_rounded,
      imagePath: 'assets/images/onboarding_3.jpg',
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
            // Top Bar with Skip
            Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.centerRight,
              child: !isLast
                  ? TextButton(
                      onPressed: _completeOnboarding,
                      child: const Text(
                        'Skip',
                        style: TextStyle(
                          color: Color(0xFF0F3959),
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            // PageView displaying each slide separately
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            // Individual Slide Image
                            Image.asset(
                              step.imagePath,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Center(
                                  child: Icon(
                                    step.icon,
                                    size: 80,
                                    color: AppColors.primary,
                                  ),
                                );
                              },
                            ),
                            // Interactive Overlay to ensure tap on bottom button triggers slide change / completion
                            Positioned(
                              left: 16,
                              right: 16,
                              bottom: 16,
                              height: 56,
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(28),
                                  onTap: () {
                                    if (isLast) {
                                      _completeOnboarding();
                                    } else {
                                      _pageController.nextPage(
                                        duration:
                                            const Duration(milliseconds: 300),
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
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
