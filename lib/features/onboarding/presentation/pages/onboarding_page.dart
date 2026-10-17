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
        body: Stack(
          children: [
            Positioned.fill(
              child: PageView(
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
            ),
            // Bottom Action Area: Indicator Dots & Next / Get Started Button
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Smooth Indicator Dots
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          3,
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
                      const SizedBox(height: 18),

                      // Next / Get Started Button
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _isSubmitting ? null : _handleNext,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0E395B),
                            foregroundColor: Colors.white,
                            disabledBackgroundColor:
                                const Color(0xFF0E395B).withAlpha(150),
                            elevation: 0,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: _isSubmitting
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white),
                                  ),
                                )
                              : Text(
                                  _currentPage == 2 ? 'Get Started' : 'Next',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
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
              padding: const EdgeInsets.fromLTRB(56, 0, 56, 80),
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
        const Positioned.fill(
          child: CustomPaint(
            painter: _Screen2CurvedBackgroundPainter(),
          ),
        ),
        SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(40, 0, 40, 80),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      const CustomPaint(
                        size: Size(116, 116),
                        painter: _DecorativeStrokesPainter(
                          strokeColor: Color(0xFF0077E6),
                        ),
                      ),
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
  /// - Full-screen portrait layout with white background & subtle light-blue gradient
  /// - Soft blue & mint-green curved shapes in top-left & bottom-right corners
  /// - Faint light-blue sports stadium illustration across bottom with subtle floodlights
  /// - Playxera logo inside large circular outline with blue-to-green gradient border
  /// - Two-line heading: "Play, " (navy), "Compete &" (vivid blue), "\nImprove" (bright green)
  /// - Subtitle: "Track your player sports profile, participate in local tournaments and level up your game with AI."
  Widget _buildScreen3(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    return Stack(
      children: [
        // Stadium & gradient curved background
        const Positioned.fill(
          child: CustomPaint(
            painter: _Screen3StadiumBackgroundPainter(),
          ),
        ),
        SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(40, 0, 40, 80),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Playxera Logo in circular outline with blue-to-green gradient border
                  Container(
                    width: 120,
                    height: 120,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF0077E6), // Vivid blue
                          Color(0xFF06B6D4), // Cyan
                          Color(0xFF10B981), // Bright green
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x140077E6),
                          blurRadius: 18,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(3.5),
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.white,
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
                  ),
                  const SizedBox(height: 38),

                  // Heading:
                  // Line 1: “Play,” (navy) + “Compete &” (vivid blue)
                  // Line 2: “Improve” (bright green)
                  Text.rich(
                    const TextSpan(
                      children: [
                        TextSpan(
                          text: 'Play, ',
                          style: TextStyle(
                            color: Color(0xFF0E395B),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        TextSpan(
                          text: 'Compete &\n',
                          style: TextStyle(
                            color: Color(0xFF0077E6),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        TextSpan(
                          text: 'Improve',
                          style: TextStyle(
                            color: Color(0xFF10B981),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: (size.width * 0.076).clamp(26.0, 32.0),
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

/// Screen 3 Stadium & subtle gradient curved background
class _Screen3StadiumBackgroundPainter extends CustomPainter {
  const _Screen3StadiumBackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Clean white to very subtle light-blue gradient
    final baseGradientPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white,
          Color(0xFFFAFDFE),
          Color(0xFFF3F8FD),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), baseGradientPaint);

    // 2. Soft blue & mint-green curved shapes in top-left corner
    final topLeftBlue = Paint()
      ..color = const Color(0xFFE8F2FA)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    final tlPath1 = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.70, 0)
      ..quadraticBezierTo(w * 0.38, h * 0.15, 0, h * 0.26)
      ..close();
    canvas.drawPath(tlPath1, topLeftBlue);

    final topLeftMint = Paint()
      ..color = const Color(0xFFD4F4E7).withOpacity(0.65)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    final tlPath2 = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.44, 0)
      ..quadraticBezierTo(w * 0.20, h * 0.09, 0, h * 0.17)
      ..close();
    canvas.drawPath(tlPath2, topLeftMint);

    // 3. Soft blue & mint-green curved shapes in bottom-right corner
    final brPath1 = Path()
      ..moveTo(w * 0.30, h)
      ..quadraticBezierTo(w * 0.62, h * 0.85, w, h * 0.74)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(brPath1, topLeftBlue);

    final brPath2 = Path()
      ..moveTo(w * 0.54, h)
      ..quadraticBezierTo(w * 0.78, h * 0.90, w, h * 0.82)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(brPath2, topLeftMint);

    // 4. Faint light-blue sports stadium illustration across bottom
    final stadiumOutline = Paint()
      ..color = const Color(0xFF0077E6).withOpacity(0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    final turfFill = Paint()
      ..color = const Color(0xFF10B981).withOpacity(0.06)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    // Curved turf pitch line
    final turfPath = Path()
      ..moveTo(0, h)
      ..lineTo(0, h * 0.93)
      ..quadraticBezierTo(w * 0.5, h * 0.88, w, h * 0.93)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(turfPath, turfFill);

    // Outer stadium roofline bowl arc
    final bowlPath = Path()
      ..moveTo(w * 0.06, h * 0.94)
      ..quadraticBezierTo(w * 0.5, h * 0.81, w * 0.94, h * 0.94);
    canvas.drawPath(bowlPath, stadiumOutline);

    // Stadium seating tiers
    final tier1 = Path()
      ..moveTo(w * 0.12, h * 0.945)
      ..quadraticBezierTo(w * 0.5, h * 0.84, w * 0.88, h * 0.945);
    canvas.drawPath(tier1, stadiumOutline);

    final tier2 = Path()
      ..moveTo(w * 0.18, h * 0.95)
      ..quadraticBezierTo(w * 0.5, h * 0.87, w * 0.82, h * 0.95);
    canvas.drawPath(tier2, stadiumOutline);

    // Vertical facade ribs / architectural arches along the bowl
    for (double i = 0.20; i <= 0.80; i += 0.06) {
      final x = w * i;
      final normX = 2 * (i - 0.5);
      final yTop = h * (0.81 + 0.08 * (normX * normX));
      final yBottom = h * (0.87 + 0.06 * (normX * normX));
      canvas.drawLine(Offset(x, yTop), Offset(x, yBottom), stadiumOutline);
    }

    // 5. Subtle stadium floodlights on both sides
    _drawFloodlightTower(
      canvas: canvas,
      poleBase: Offset(w * 0.08, h * 0.90),
      headCenter: Offset(w * 0.10, h * 0.72),
      isLeft: true,
      w: w,
      h: h,
    );

    _drawFloodlightTower(
      canvas: canvas,
      poleBase: Offset(w * 0.92, h * 0.90),
      headCenter: Offset(w * 0.90, h * 0.72),
      isLeft: false,
      w: w,
      h: h,
    );
  }

  void _drawFloodlightTower({
    required Canvas canvas,
    required Offset poleBase,
    required Offset headCenter,
    required bool isLeft,
    required double w,
    required double h,
  }) {
    final lightColor = const Color(0xFF0077E6).withOpacity(0.18);
    final lightGlow = const Color(0xFF38BDF8).withOpacity(0.08);

    final towerPaint = Paint()
      ..color = lightColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    // Floodlight mast / tower
    canvas.drawLine(poleBase, headCenter, towerPaint);

    // Cross-bracing on mast
    final midOffset = Offset(
      (poleBase.dx + headCenter.dx) / 2,
      (poleBase.dy + headCenter.dy) / 2,
    );
    canvas.drawLine(
      Offset(midOffset.dx - (isLeft ? 4 : -4), midOffset.dy),
      Offset(midOffset.dx + (isLeft ? 4 : -4), midOffset.dy),
      towerPaint,
    );

    // Floodlight head crossbar
    const barHalf = 14.0;
    canvas.drawLine(
      Offset(headCenter.dx - barHalf, headCenter.dy - 3),
      Offset(headCenter.dx + barHalf, headCenter.dy + 3),
      towerPaint,
    );

    // Individual lamps on head
    final lampPaint = Paint()
      ..color = const Color(0xFF0077E6).withOpacity(0.22)
      ..style = PaintingStyle.fill;

    for (int j = -2; j <= 2; j++) {
      final lx = headCenter.dx + j * 6.0;
      final ly = headCenter.dy + j * 1.5;
      canvas.drawCircle(Offset(lx, ly), 2.2, lampPaint);
    }

    // Faint light beam cone pointing inward towards stadium center
    final coneTargetX = isLeft ? w * 0.40 : w * 0.60;
    final coneTargetY = h * 0.92;

    final conePath = Path()
      ..moveTo(headCenter.dx - 6, headCenter.dy)
      ..lineTo(headCenter.dx + 6, headCenter.dy)
      ..lineTo(coneTargetX + 30, coneTargetY)
      ..lineTo(coneTargetX - 30, coneTargetY)
      ..close();

    final conePaint = Paint()
      ..shader = LinearGradient(
        begin: isLeft ? Alignment.topLeft : Alignment.topRight,
        end: isLeft ? Alignment.bottomRight : Alignment.bottomLeft,
        colors: [
          lightGlow,
          Colors.transparent,
        ],
      ).createShader(conePath.getBounds())
      ..style = PaintingStyle.fill;

    canvas.drawPath(conePath, conePaint);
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
