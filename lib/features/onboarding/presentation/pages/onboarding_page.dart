import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../../auth/presentation/providers/auth_state.dart';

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
  bool _isSubmitting = false;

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

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _handleFinish({required bool skipped}) async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);

    try {
      final storage = ref.read(storageServiceProvider);
      await storage.setBool(AppConstants.onboardingCompletedKey, true);

      final authState = ref.read(authNotifierProvider);
      final isAuthenticated = authState is Authenticated;

      if (isAuthenticated) {
        // Persist onboarding status to backend database for logged-in users
        final authRepo = ref.read(authRepositoryProvider);
        await authRepo.updateOnboarding(onboardingCompleted: true);
      }

      if (!mounted) return;

      if (isAuthenticated) {
        context.go(AppRoutes.home);
      } else {
        context.go(AppRoutes.login);
      }
    } catch (_) {
      if (mounted) {
        final authState = ref.read(authNotifierProvider);
        if (authState is Authenticated) {
          context.go(AppRoutes.home);
        } else {
          context.go(AppRoutes.login);
        }
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _currentPage == _steps.length - 1;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        actions: [
          TextButton(
            onPressed: _isSubmitting ? null : () => _handleFinish(skipped: true),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 20),
            ),
            child: Text(
              'Skip',
              style: TextStyle(
                color: _isSubmitting
                    ? AppColors.lightTextMuted
                    : const Color(0xFF64748B),
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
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
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Centered checkered flag inside a small light-grey circular container
                        Container(
                          width: 80,
                          height: 80,
                          decoration: const BoxDecoration(
                            color: Color(0xFFF1F5F9),
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            step.icon,
                            size: 40,
                            color: const Color(0xFF0E395B),
                          ),
                        ),
                        const SizedBox(height: 36),
                        // Dark navy-blue heading
                        Text(
                          step.title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0E395B),
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 14),
                        // Subtitle
                        Text(
                          step.description,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w400,
                            color: Color(0xFF64748B),
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            // Three small pagination indicators centered near the bottom
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _steps.length,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _currentPage == index ? 22 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: _currentPage == index
                        ? const Color(0xFF0E395B)
                        : const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
            // Full-width navy-blue Next button with white text and slightly rounded corners
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isSubmitting
                      ? null
                      : () {
                          if (isLast) {
                            _handleFinish(skipped: false);
                          } else {
                            _pageController.nextPage(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                            );
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0E395B),
                    foregroundColor: Colors.white,
                    disabledBackgroundColor:
                        const Color(0xFF0E395B).withAlpha(150),
                    elevation: 0,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Text(
                          isLast ? 'Get Started' : 'Next',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
