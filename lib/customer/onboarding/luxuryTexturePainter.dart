
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

class LuxuryBackground extends StatelessWidget {
  final bool isDark;
  final Widget child;

  const LuxuryBackground({
    super.key,
    required this.isDark,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Luxury gradient background
        Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0, -0.25),
              radius: 1.15,
              colors: isDark
                  ? const [
                Color(0xFF30271A),
                Color(0xFF1D1A14),
                Color(0xFF080808),
              ]
                  : const [
                Color(0xFFFFFDF7),
                Color(0xFFF6F0E3),
                Color(0xFFECE2D0),
              ],
            ),
          ),
        ),

        // Optimized texture
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: LuxuryTexturePainter(
                  isDark: isDark,
                ),
              ),
            ),
          ),
        ),

        // Golden spotlight
        Positioned(
          top: -150,
          left: -100,
          right: -100,
          child: IgnorePointer(
            child: Container(
              height: 400,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFFC6A15B)
                        .withOpacity(isDark ? 0.13 : 0.16),
                    const Color(0xFFC6A15B).withOpacity(0.04),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ),

        // Vignette
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  radius: 1.1,
                  colors: [
                    Colors.transparent,
                    isDark
                        ? Colors.black.withOpacity(0.28)
                        : const Color(0xFF9C8150).withOpacity(0.08),
                  ],
                ),
              ),
            ),
          ),
        ),

        // Screen content
        child,
      ],
    );
  }
}

class LuxuryTexturePainter extends CustomPainter {
  final bool isDark;

  LuxuryTexturePainter({
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final List<Offset> brightPoints = [];
    final List<Offset> softPoints = [];

    for (double x = 0; x < size.width; x += 12) {
      for (double y = 0; y < size.height; y += 12) {
        final value = ((x.toInt() * 17 + y.toInt() * 13) % 11);

        if (value == 0) {
          brightPoints.add(Offset(x, y));
        } else if (value % 3 == 0) {
          softPoints.add(Offset(x, y));
        }
      }
    }

    if (brightPoints.isNotEmpty) {
      canvas.drawPoints(
        ui.PointMode.points,
        brightPoints,
        Paint()
          ..color = isDark
              ? Colors.white.withOpacity(0.045)
              : Colors.black.withOpacity(0.025)
          ..strokeWidth = 1.2
          ..strokeCap = StrokeCap.round,
      );
    }

    if (softPoints.isNotEmpty) {
      canvas.drawPoints(
        ui.PointMode.points,
        softPoints,
        Paint()
          ..color = isDark
              ? Colors.white.withOpacity(0.009)
              : Colors.black.withOpacity(0.005)
          ..strokeWidth = 1
          ..strokeCap = StrokeCap.round,
      );
    }

    final linePath = Path();

    for (double y = 0; y < size.height; y += 24) {
      linePath.moveTo(0, y);
      linePath.lineTo(size.width, y);
    }

    canvas.drawPath(
      linePath,
      Paint()
        ..strokeWidth = 0.45
        ..style = PaintingStyle.stroke
        ..color = isDark
            ? Colors.white.withOpacity(0.025)
            : Colors.black.withOpacity(0.015),
    );
  }

  @override
  bool shouldRepaint(
      covariant LuxuryTexturePainter oldDelegate,
      ) {
    return oldDelegate.isDark != isDark;
  }
}
