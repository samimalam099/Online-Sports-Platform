import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../../auth/presentation/providers/auth_state.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  bool _isSubmitting = false;

  Future<void> _handleFinish() async {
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
    final size = MediaQuery.sizeOf(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _isSubmitting ? null : _handleFinish,
          onHorizontalDragEnd: (_) {
            if (!_isSubmitting) _handleFinish();
          },
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // 1. Clean white background with very light blue diagonal geometric shapes
              Positioned.fill(
                child: CustomPaint(
                  painter: _DiagonalGeometricBackgroundPainter(),
                ),
              ),

              // 2. Cropped sports images along the left and right edges
              // Cricket (Top Left)
              Positioned(
                top: size.height * 0.14,
                left: -28,
                child: const _CroppedSportBadge(
                  size: 92,
                  imageAlignment: Alignment(0.85, 0.70),
                  fallbackIcon: Icons.sports_cricket_rounded,
                  sportName: 'Cricket',
                ),
              ),

              // Tennis (Top Right)
              Positioned(
                top: size.height * 0.20,
                right: -28,
                child: const _CroppedSportBadge(
                  size: 92,
                  imageAlignment: Alignment(0.08, 0.68),
                  fallbackIcon: Icons.sports_tennis_rounded,
                  sportName: 'Tennis',
                ),
              ),

              // Football (Bottom Left)
              Positioned(
                bottom: size.height * 0.14,
                left: -26,
                child: const _CroppedSportBadge(
                  size: 98,
                  imageAlignment: Alignment(-0.68, 0.46),
                  fallbackIcon: Icons.sports_soccer_rounded,
                  sportName: 'Football',
                ),
              ),

              // Basketball (Bottom Right)
              Positioned(
                bottom: size.height * 0.18,
                right: -26,
                child: const _CroppedSportBadge(
                  size: 96,
                  imageAlignment: Alignment(0.38, 0.46),
                  fallbackIcon: Icons.sports_basketball_rounded,
                  sportName: 'Basketball',
                ),
              ),

              // 3. Central Content: Centered horizontally, bright, uncluttered, spacious
              SafeArea(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 56),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Centered light blue-grey circular container with Playxera logo
                        Container(
                          width: 92,
                          height: 92,
                          decoration: const BoxDecoration(
                            color: Color(0xFFF1F5F9),
                            shape: BoxShape.circle,
                          ),
                          padding: const EdgeInsets.all(20),
                          child: Image.asset(
                            'assets/images/app_icon.png',
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.sports_score_rounded,
                              size: 44,
                              color: Color(0xFF0E395B),
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),

                        // Heading: "Find Your Game" ("Find Your" dark navy blue, "Game" bright blue)
                        Text.rich(
                          const TextSpan(
                            children: [
                              TextSpan(
                                text: 'Find Your ',
                                style: TextStyle(
                                  color: Color(0xFF0E395B),
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              TextSpan(
                                text: 'Game',
                                style: TextStyle(
                                  color: Color(0xFF0077E6),
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: (size.width * 0.07).clamp(24.0, 30.0),
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Subtitle: readable grey-blue text, centered, natural line wrapping
                        const Text(
                          'Discover nearby grounds, courts, academies and matches across India tailored to your preferred sports.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w400,
                            color: Color(0xFF64748B),
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Subtle non-intrusive progress spinner if actively transitioning
              if (_isSubmitting)
                const Positioned(
                  bottom: 32,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF0E395B)),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CroppedSportBadge extends StatelessWidget {
  final double size;
  final Alignment imageAlignment;
  final IconData fallbackIcon;
  final String sportName;

  const _CroppedSportBadge({
    required this.size,
    required this.imageAlignment,
    required this.fallbackIcon,
    required this.sportName,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(
          color: Colors.white,
          width: 3.5,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x180E395B),
            blurRadius: 16,
            spreadRadius: 1,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: ClipOval(
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Use sports photography asset
            Image.asset(
              'assets/images/onboarding_photo_1.png',
              alignment: imageAlignment,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: const Color(0xFFF1F5F9),
                child: Center(
                  child: Icon(
                    fallbackIcon,
                    size: size * 0.45,
                    color: const Color(0xFF0E395B),
                  ),
                ),
              ),
            ),
            // Soft subtle gradient overlay to gently blend into white canvas
            Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 0.9,
                  colors: [
                    Colors.transparent,
                    Colors.black.withAlpha(20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DiagonalGeometricBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Palette: Clean, very light blue diagonal geometric accents
    final paint1 = Paint()
      ..color = const Color(0xFFF0F6FC)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final paint2 = Paint()
      ..color = const Color(0xFFE8F1FA)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final paint3 = Paint()
      ..color = const Color(0xFFEEF5FD)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    // 1. Top-left diagonal wedge
    final path1 = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.75, 0)
      ..lineTo(0, h * 0.32)
      ..close();
    canvas.drawPath(path1, paint1);

    // 2. Secondary soft top-left diagonal facet
    final path2 = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.45, 0)
      ..lineTo(0, h * 0.18)
      ..close();
    canvas.drawPath(path2, paint2);

    // 3. Top-right subtle diagonal stripe
    final path3 = Path()
      ..moveTo(w * 0.60, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h * 0.16)
      ..lineTo(w * 0.30, 0)
      ..close();
    canvas.drawPath(path3, paint3);

    // 4. Bottom-left diagonal geometric shape
    final path4 = Path()
      ..moveTo(0, h * 0.75)
      ..lineTo(w * 0.55, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(path4, paint1);

    // 5. Bottom-right diagonal geometric polygon
    final path5 = Path()
      ..moveTo(w * 0.35, h)
      ..lineTo(w, h * 0.65)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(path5, paint3);

    // 6. Overlapping bottom-right facet
    final path6 = Path()
      ..moveTo(w * 0.60, h)
      ..lineTo(w, h * 0.80)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(path6, paint2);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
