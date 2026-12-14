import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/page_transitions.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/property_provider.dart';
import '../../widgets/role_guard.dart';
import '../onboarding/onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.92,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _controller.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeApp();
    });
  }

  Future<void> _initializeApp() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final propertyProvider = Provider.of<PropertyProvider>(
      context,
      listen: false,
    );

    try {
      final splashDelay = Future.delayed(const Duration(milliseconds: 2000));
      await authProvider.init();
      await Future.wait([
        propertyProvider.refreshForUser(authProvider.currentUser),
        splashDelay,
      ]);
    } catch (e) {
      debugPrint('Initialization error handled: $e');
    }

    if (!mounted) return;

    final Widget targetScreen = authProvider.isAuthenticated
        ? RoleRouter.homeForUser(authProvider.currentUser)
        : const OnboardingScreen();

    Navigator.of(context).pushReplacement(SknkPageRoute(page: targetScreen));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Background soft diagonal pastel curves matching 01-splash.png
          Positioned.fill(
            child: CustomPaint(painter: _SplashBackgroundPainter()),
          ),

          // Center Logo and text
          Center(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Brand Icon Container
                    Container(
                      width: 124,
                      height: 124,
                      decoration: BoxDecoration(
                        color: AppColors.dark,
                        borderRadius: BorderRadius.circular(36),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.dark.withValues(alpha: 0.12),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Image.asset(
                        'assets/images/logo.jpg',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Center(
                          child: Icon(
                            Icons.all_inclusive_rounded,
                            size: 64,
                            color: AppColors.lime,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // App Title
                    Text(
                      'سكنك',
                      style: GoogleFonts.cairo(
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        color: AppColors.dark,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Lime Tagline Pill
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.lime,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Text(
                        'سكنك الطلابي بأمان وسهولة',
                        style: GoogleFonts.cairo(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColors.dark,
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Muted Session Check Text
                    Text(
                      'جارٍ فحص جلسة تسجيل الدخول...',
                      style: GoogleFonts.cairo(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SplashBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Top-Right Lime Soft Glow
    final paintLime = Paint()
      ..color = const Color(0xFFF4FDCF).withValues(alpha: 0.7)
      ..style = PaintingStyle.fill;

    final pathTop = Path();
    pathTop.moveTo(size.width * 0.45, 0);
    pathTop.quadraticBezierTo(
      size.width * 0.55,
      size.height * 0.14,
      size.width,
      size.height * 0.08,
    );
    pathTop.lineTo(size.width, 0);
    pathTop.close();
    canvas.drawPath(pathTop, paintLime);

    // Diagonal Soft Lavender Band
    final paintLavender = Paint()
      ..color = const Color(0xFFF5EDFC).withValues(alpha: 0.75)
      ..style = PaintingStyle.fill;

    final pathBand = Path();
    pathBand.moveTo(0, size.height * 0.32);
    pathBand.lineTo(size.width, size.height * 0.52);
    pathBand.lineTo(size.width, size.height * 0.62);
    pathBand.lineTo(0, size.height * 0.42);
    pathBand.close();
    canvas.drawPath(pathBand, paintLavender);

    // Bottom-Left Soft Glow
    final paintBottom = Paint()
      ..color = const Color(0xFFF6F3FC).withValues(alpha: 0.8)
      ..style = PaintingStyle.fill;

    final pathBottom = Path();
    pathBottom.moveTo(0, size.height * 0.88);
    pathBottom.quadraticBezierTo(
      size.width * 0.35,
      size.height * 0.94,
      size.width * 0.38,
      size.height,
    );
    pathBottom.lineTo(0, size.height);
    pathBottom.close();
    canvas.drawPath(pathBottom, paintBottom);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
