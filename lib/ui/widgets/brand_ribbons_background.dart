import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// Full-viewport decorative curved ribbons (شرط مقوسة) in brand Bordo and Forest Green
/// positioned along the sides and corners from top and bottom.
/// Guaranteed to fill the full screen height from top to the absolute bottom of the app.
class BrandRibbonsBackground extends StatelessWidget {
  final Widget child;

  const BrandRibbonsBackground({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final mediaQuery = MediaQuery.of(context);
        final width = constraints.hasBoundedWidth && constraints.maxWidth > 0
            ? constraints.maxWidth
            : mediaQuery.size.width;
        final height = constraints.hasBoundedHeight && constraints.maxHeight > 0
            ? constraints.maxHeight
            : mediaQuery.size.height;

        return SizedBox(
          width: width,
          height: height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Background curved brand stripes - guaranteed full coverage
              Positioned.fill(
                child: RepaintBoundary(
                  child: CustomPaint(
                    size: Size(width, height),
                    painter: const BrandRibbonsPainter(),
                  ),
                ),
              ),

              // Foreground page content
              child,
            ],
          ),
        );
      },
    );
  }
}

class BrandRibbonsPainter extends CustomPainter {
  const BrandRibbonsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // --- 1. TOP-LEFT CORNER STRIPES (Green outer ribbon, crisp cream line, Bordo inner ribbon) ---

    // Outer Forest Green ribbon (bleeds past -10, -10)
    final greenTopLeft = Path();
    greenTopLeft.moveTo(-10, -10);
    greenTopLeft.lineTo(w * 0.44, -10);
    greenTopLeft.cubicTo(
      w * 0.26, h * 0.05,
      w * 0.14, h * 0.14,
      -10, h * 0.22,
    );
    greenTopLeft.close();

    final greenTopPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF0F3D3A),
          Color(0xFF145450),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w * 0.44, h * 0.22));
    canvas.drawPath(greenTopLeft, greenTopPaint);

    // Inner Deep Bordo ribbon
    final bordoTopLeft = Path();
    bordoTopLeft.moveTo(-10, -10);
    bordoTopLeft.lineTo(w * 0.34, -10);
    bordoTopLeft.cubicTo(
      w * 0.18, h * 0.04,
      w * 0.09, h * 0.10,
      -10, h * 0.16,
    );
    bordoTopLeft.close();

    final bordoTopPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF8A1E29),
          Color(0xFF5A0E16),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w * 0.34, h * 0.16));
    canvas.drawPath(bordoTopLeft, bordoTopPaint);

    // Crisp Cream separating stroke
    final creamTopStroke = Path();
    creamTopStroke.moveTo(w * 0.34, -10);
    creamTopStroke.cubicTo(
      w * 0.18, h * 0.04,
      w * 0.09, h * 0.10,
      -10, h * 0.16,
    );
    final creamStrokePaint = Paint()
      ..color = AppColors.background
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(creamTopStroke, creamStrokePaint);

    // Accent delicate line along Green edge
    final accentTopStroke = Path();
    accentTopStroke.moveTo(w * 0.44, -10);
    accentTopStroke.cubicTo(
      w * 0.26, h * 0.05,
      w * 0.14, h * 0.14,
      -10, h * 0.22,
    );
    final accentStrokePaint = Paint()
      ..color = AppColors.background.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawPath(accentTopStroke, accentStrokePaint);


    // --- 2. BOTTOM-RIGHT CORNER STRIPES (Reaches all the way to absolute bottom & beyond) ---

    // Outer Forest Green ribbon (bleeds past w + 10, h + 30 so zero gap is possible)
    final greenBottomRight = Path();
    greenBottomRight.moveTo(w + 10, h + 30);
    greenBottomRight.lineTo(w * 0.50, h + 30);
    greenBottomRight.cubicTo(
      w * 0.72, h * 0.94,
      w * 0.86, h * 0.84,
      w + 10, h * 0.75,
    );
    greenBottomRight.close();

    final greenBottomPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.bottomRight,
        end: Alignment.topLeft,
        colors: [
          Color(0xFF0F3D3A),
          Color(0xFF145450),
        ],
      ).createShader(Rect.fromLTWH(w * 0.50, h * 0.75, w * 0.50 + 10, h * 0.25 + 30));
    canvas.drawPath(greenBottomRight, greenBottomPaint);

    // Inner Deep Bordo ribbon
    final bordoBottomRight = Path();
    bordoBottomRight.moveTo(w + 10, h + 30);
    bordoBottomRight.lineTo(w * 0.62, h + 30);
    bordoBottomRight.cubicTo(
      w * 0.80, h * 0.95,
      w * 0.91, h * 0.89,
      w + 10, h * 0.82,
    );
    bordoBottomRight.close();

    final bordoBottomPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.bottomRight,
        end: Alignment.topLeft,
        colors: [
          Color(0xFF8A1E29),
          Color(0xFF5A0E16),
        ],
      ).createShader(Rect.fromLTWH(w * 0.62, h * 0.82, w * 0.38 + 10, h * 0.18 + 30));
    canvas.drawPath(bordoBottomRight, bordoBottomPaint);

    // Crisp Cream separating stroke
    final creamBottomStroke = Path();
    creamBottomStroke.moveTo(w * 0.62, h + 30);
    creamBottomStroke.cubicTo(
      w * 0.80, h * 0.95,
      w * 0.91, h * 0.89,
      w + 10, h * 0.82,
    );
    canvas.drawPath(creamBottomStroke, creamStrokePaint);

    // Accent delicate line along Green edge
    final accentBottomStroke = Path();
    accentBottomStroke.moveTo(w * 0.50, h + 30);
    accentBottomStroke.cubicTo(
      w * 0.72, h * 0.94,
      w * 0.86, h * 0.84,
      w + 10, h * 0.75,
    );
    canvas.drawPath(accentBottomStroke, accentStrokePaint);


    // --- 3. COMPLEMENTARY CORNER ACCENTS (Top-Right and Bottom-Left) ---

    // Top-Right subtle organic arc
    final topRightArc = Path();
    topRightArc.moveTo(w * 0.80, -10);
    topRightArc.cubicTo(
      w * 0.88, h * 0.04,
      w * 0.94, h * 0.07,
      w + 10, h * 0.10,
    );
    final subtleGreenPaint = Paint()
      ..color = AppColors.green.withValues(alpha: 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(topRightArc, subtleGreenPaint);

    final topRightArcBordo = Path();
    topRightArcBordo.moveTo(w * 0.85, -10);
    topRightArcBordo.cubicTo(
      w * 0.92, h * 0.03,
      w * 0.96, h * 0.05,
      w + 10, h * 0.07,
    );
    final subtleBordoPaint = Paint()
      ..color = AppColors.bordo.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(topRightArcBordo, subtleBordoPaint);

    // Bottom-Left subtle organic arc (extends to h + 30)
    final bottomLeftArc = Path();
    bottomLeftArc.moveTo(-10, h * 0.88);
    bottomLeftArc.cubicTo(
      w * 0.06, h * 0.93,
      w * 0.12, h * 0.97,
      w * 0.20, h + 30,
    );
    canvas.drawPath(bottomLeftArc, subtleGreenPaint);

    final bottomLeftArcBordo = Path();
    bottomLeftArcBordo.moveTo(-10, h * 0.92);
    bottomLeftArcBordo.cubicTo(
      w * 0.04, h * 0.95,
      w * 0.08, h * 0.98,
      w * 0.15, h + 30,
    );
    canvas.drawPath(bottomLeftArcBordo, subtleBordoPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
