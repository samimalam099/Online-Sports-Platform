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

  const OnboardingStepData({
    required this.title,
    required this.description,
    required this.icon,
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
      icon: Icons.sports_score_rounded,
    ),
    OnboardingStepData(
      title: 'Find Academies, Coaches & Grounds',
      description:
          'Book indoor/outdoor sports courts, hire certified coaches and join top-rated sports academies easily.',
      icon: Icons.stadium_rounded,
    ),
    OnboardingStepData(
      title: 'Play, Compete & Improve',
      description:
          'Track your player sports profile, participate in local tournaments and level up your game with AI.',
      icon: Icons.emoji_events_rounded,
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
    final theme = Theme.of(context);
    final isLast = _currentPage == _steps.length - 1;

    return Scaffold(
      appBar: AppBar(
        actions: [
          if (!isLast)
            TextButton(
              onPressed: _completeOnboarding,
              child: const Text('Skip'),
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _steps.length,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                itemBuilder: (context, index) {
                  final step = _steps[index];
                  return Center(
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: AppSpacing.insetAllLg,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(28),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withAlpha(30),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                step.icon,
                                size: 72,
                                color: AppColors.primary,
                              ),
                            ),
                            AppSpacing.gapLg,
                            Text(
                              step.title,
                              style: theme.textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            AppSpacing.gapMd,
                            Text(
                              step.description,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: theme.textTheme.bodySmall?.color,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _steps.length,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _currentPage == index ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _currentPage == index
                        ? AppColors.primary
                        : AppColors.darkBorder,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
            AppSpacing.gapLg,
            Padding(
              padding: AppSpacing.insetAllLg,
              child: AppButton(
                width: double.infinity,
                text: isLast ? 'Get Started' : 'Next',
                onPressed: () {
                  if (isLast) {
                    _completeOnboarding();
                  } else {
                    _pageController.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeIn,
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

