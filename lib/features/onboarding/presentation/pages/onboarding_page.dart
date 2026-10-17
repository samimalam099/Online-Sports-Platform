import 'dart:math' as math;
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
  final int initialPage;

  const OnboardingPage({
    super.key,
    this.initialPage = 0,
  });

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  late final PageController _pageController;
  late int _currentPage;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _currentPage = widget.initialPage.clamp(0, 2);
    _pageController = PageController(initialPage: _currentPage);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _handleNext() {
    if (_isSubmitting) return;
    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _handleFinish();
    }
  }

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
          onTap: _handleNext,
          child: Stack(
            children: [
              PageView(
                controller: _pageController,
                physics: const BouncingScrollPhysics(),
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                children: [
                  _buildScreen1(context),
                  _buildScreen2(context),
                  _buildScreen3(context),
                ],
              ),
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
                        valueColor:
                            AlwaysStoppedAnimation<Color>(Color(0xFF0E395B)),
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

  /// Screen 1: "Find Your Game" (Diagonal geometric background + cropped edge sports)
  Widget _buildScreen1(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        const Positioned.fill(
          child: CustomPaint(
            painter: _DiagonalGeometricBackgroundPainter(),
          ),
        ),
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
        SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 56),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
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
      ],
    );
  }

  /// Screen 2: "Find Academies, Coaches & Grounds"
  /// - White & very light blue background with soft geometric curved shapes in top-left & bottom-right corners
  /// - Clean, bright, spacious center with no sports photographs
  /// - Large, circular pale-blue container with Playxera logo & six blue decorative strokes around circle
  /// - Two-line heading: "Find Academies," (dark navy) & "Coaches & Grounds" (bright blue)
  /// - Subtitle: "Book indoor/outdoor sports courts, hire certified coaches and join top-rated sports academies easily."
  Widget _buildScreen2(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    return Stack(
      children: [
        // Corner curved geometric background
        const Positioned.fill(
          child: CustomPaint(
            painter: _Screen2CurvedBackgroundPainter(),
          ),
        ),
        SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Playxera Logo in large circular pale-blue container with 6 decorative strokes
                  Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      // Six small blue decorative strokes radiating outward around the circle
                      const CustomPaint(
                        size: Size(116, 116),
                        painter: _DecorativeStrokesPainter(
                          strokeColor: Color(0xFF0077E6),
                        ),
                      ),
                      // Large, circular, pale-blue container
                      Container(
                        width: 116,
                        height: 116,
                        decoration: const BoxDecoration(
                          color: Color(0xFFEAF2FA),
                          shape: BoxShape.circle,
                        ),
                        padding: const EdgeInsets.all(22),
                        child: Image.asset(
                          'assets/images/app_icon.png',
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.sports_score_rounded,
                            size: 52,
                            color: Color(0xFF0E395B),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 38),

                  // Heading:
                  // First line: dark navy blue
                  // Second line: bright blue
                  Text.rich(
                    const TextSpan(
                      children: [
                        TextSpan(
                          text: 'Find Academies,\n',
                          style: TextStyle(
                            color: Color(0xFF0E395B),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        TextSpan(
                          text: 'Coaches & Grounds',
                          style: TextStyle(
                            color: Color(0xFF0077E6),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: (size.width * 0.072).clamp(24.0, 30.0),
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Subtitle
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: size.width * 0.84),
                    child: const Text(
                      'Book indoor/outdoor sports courts, hire certified coaches and join top-rated sports academies easily.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w400,
                        color: Color(0xFF64748B),
                        height: 1.55,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Screen 3: "Play, Compete & Improve"
  Widget _buildScreen3(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    return Stack(
      children: [
        const Positioned.fill(
          child: CustomPaint(
            painter: _Screen3BackgroundPainter(),
          ),
        ),
        SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 104,
                    height: 104,
                    decoration: const BoxDecoration(
                      color: Color(0xFFEAF2FA),
                      shape: BoxShape.circle,
                    ),
                    padding: const EdgeInsets.all(22),
                    child: Image.asset(
                      'assets/images/app_icon.png',
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.emoji_events_rounded,
                        size: 50,
                        color: Color(0xFF0E395B),
                      ),
                    ),
                  ),
                  const SizedBox(height: 38),
                  Text.rich(
                    const TextSpan(
                      children: [
                        TextSpan(
                          text: 'Play, Compete\n',
                          style: TextStyle(
                            color: Color(0xFF0E395B),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        TextSpan(
                          text: '& Improve',
                          style: TextStyle(
                            color: Color(0xFF0077E6),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: (size.width * 0.072).clamp(24.0, 30.0),
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 18),
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: size.width * 0.84),
                    child: const Text(
                      'Track your player sports profile, participate in local tournaments and level up your game with AI.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w400,
                        color: Color(0xFF64748B),
                        height: 1.55,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Six small blue decorative strokes radiating outward around the circle
class _DecorativeStrokesPainter extends CustomPainter {
  final Color strokeColor;

  const _DecorativeStrokesPainter({
    this.strokeColor = const Color(0xFF0077E6),
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final paint = Paint()
      ..color = strokeColor
      ..strokeWidth = 3.4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // Six small blue decorative strokes positioned around the circle
    const angles = [
      -150.0, // Top-Left
      -90.0,  // Top-Center
      -30.0,  // Top-Right
      30.0,   // Bottom-Right
      90.0,   // Bottom-Center
      150.0,  // Bottom-Left
    ];

    const innerOffset = 8.0;
    const strokeLength = 12.0;

    for (final deg in angles) {
      final rad = deg * math.pi / 180.0;
      final startX = center.dx + (radius + innerOffset) * math.cos(rad);
      final startY = center.dy + (radius + innerOffset) * math.sin(rad);
      final endX =
          center.dx + (radius + innerOffset + strokeLength) * math.cos(rad);
      final endY =
          center.dy + (radius + innerOffset + strokeLength) * math.sin(rad);

      canvas.drawLine(Offset(startX, startY), Offset(endX, endY), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Corner curved geometric background for Screen 2
class _Screen2CurvedBackgroundPainter extends CustomPainter {
  const _Screen2CurvedBackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final softBlueLight = Paint()
      ..color = const Color(0xFFF0F6FD)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final softBlueMid = Paint()
      ..color = const Color(0xFFE5F1FC)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final softBlueAccent = Paint()
      ..color = const Color(0xFFD8EAFD)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    // Top-left corner curved shapes
    final topLeft1 = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.72, 0)
      ..quadraticBezierTo(w * 0.42, h * 0.16, 0, h * 0.28)
      ..close();
    canvas.drawPath(topLeft1, softBlueLight);

    final topLeft2 = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.48, 0)
      ..quadraticBezierTo(w * 0.24, h * 0.11, 0, h * 0.20)
      ..close();
    canvas.drawPath(topLeft2, softBlueMid);

    final topLeft3 = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.28, 0)
      ..quadraticBezierTo(w * 0.12, h * 0.07, 0, h * 0.13)
      ..close();
    canvas.drawPath(topLeft3, softBlueAccent);

    // Bottom-right corner curved shapes
    final bottomRight1 = Path()
      ..moveTo(w * 0.28, h)
      ..quadraticBezierTo(w * 0.58, h * 0.84, w, h * 0.72)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(bottomRight1, softBlueLight);

    final bottomRight2 = Path()
      ..moveTo(w * 0.52, h)
      ..quadraticBezierTo(w * 0.76, h * 0.89, w, h * 0.80)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(bottomRight2, softBlueMid);

    final bottomRight3 = Path()
      ..moveTo(w * 0.72, h)
      ..quadraticBezierTo(w * 0.88, h * 0.93, w, h * 0.87)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(bottomRight3, softBlueAccent);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Screen 3 subtle soft background
class _Screen3BackgroundPainter extends CustomPainter {
  const _Screen3BackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final paint1 = Paint()
      ..color = const Color(0xFFF0F6FD)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final paint2 = Paint()
      ..color = const Color(0xFFE6F1FB)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    // Top subtle curved arc
    final topPath = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h * 0.14)
      ..quadraticBezierTo(w * 0.5, h * 0.20, 0, h * 0.14)
      ..close();
    canvas.drawPath(topPath, paint1);

    // Bottom soft curved shape
    final bottomPath = Path()
      ..moveTo(0, h)
      ..lineTo(w, h)
      ..lineTo(w, h * 0.82)
      ..quadraticBezierTo(w * 0.5, h * 0.76, 0, h * 0.82)
      ..close();
    canvas.drawPath(bottomPath, paint2);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Cropped sport badge on the edge for Screen 1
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

/// Screen 1 Diagonal geometric painter
class _DiagonalGeometricBackgroundPainter extends CustomPainter {
  const _DiagonalGeometricBackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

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

    final path1 = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.75, 0)
      ..lineTo(0, h * 0.32)
      ..close();
    canvas.drawPath(path1, paint1);

    final path2 = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.45, 0)
      ..lineTo(0, h * 0.18)
      ..close();
    canvas.drawPath(path2, paint2);

    final path3 = Path()
      ..moveTo(w * 0.60, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h * 0.16)
      ..lineTo(w * 0.30, 0)
      ..close();
    canvas.drawPath(path3, paint3);

    final path4 = Path()
      ..moveTo(0, h * 0.75)
      ..lineTo(w * 0.55, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(path4, paint1);

    final path5 = Path()
      ..moveTo(w * 0.35, h)
      ..lineTo(w, h * 0.65)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(path5, paint3);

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
