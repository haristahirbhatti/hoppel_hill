import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../config/app_config.dart';

class HillBackground extends StatelessWidget {
  final bool isNight;
  final Widget child;

  const HillBackground({
    super.key,
    this.isNight = false,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _HillPainter(isNight: isNight),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _HillPainter extends CustomPainter {
  final bool isNight;

  const _HillPainter({required this.isNight});

  @override
  void paint(Canvas canvas, Size size) {
    final skyRect = Offset.zero & size;
    final skyPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: isNight
            ? const [AppConfig.nightSky, Color(0xFF335389)]
            : const [AppConfig.skyBlue, AppConfig.softSky],
      ).createShader(skyRect);
    canvas.drawRect(skyRect, skyPaint);

    if (isNight) {
      _drawStars(canvas, size);
      _drawMoon(canvas, size);
    } else {
      _drawSun(canvas, size);
      _drawCloud(canvas, Offset(size.width * 0.20, size.height * 0.16), 1.0);
      _drawCloud(canvas, Offset(size.width * 0.72, size.height * 0.22), 0.8);
    }

    // Back hill
    final backHillPaint = Paint()
      ..color = isNight
          ? const Color(0xFF2D6A3E)
          : AppConfig.deepMeadow.withValues(alpha: 0.75);
    final backHill = Path()
      ..moveTo(0, size.height * 0.64)
      ..quadraticBezierTo(
        size.width * 0.30,
        size.height * 0.48,
        size.width * 0.65,
        size.height * 0.58,
      )
      ..quadraticBezierTo(
        size.width * 0.86,
        size.height * 0.64,
        size.width,
        size.height * 0.56,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(backHill, backHillPaint);

    // Front Hoppel's hill
    final frontHillPaint = Paint()
      ..color = isNight ? const Color(0xFF38824B) : AppConfig.meadowGreen;
    final frontHill = Path()
      ..moveTo(0, size.height * 0.68)
      ..quadraticBezierTo(
        size.width * 0.50,
        size.height * 0.54,
        size.width,
        size.height * 0.69,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(frontHill, frontHillPaint);

    // Gentle flowers on the hill
    if (!isNight) {
      _drawFlower(canvas, Offset(size.width * 0.14, size.height * 0.78),
          AppConfig.sunnyYellow);
      _drawFlower(canvas, Offset(size.width * 0.84, size.height * 0.76),
          AppConfig.carrotOrange);
      _drawFlower(canvas, Offset(size.width * 0.52, size.height * 0.89),
          Colors.white);
    }
  }

  void _drawSun(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.84, size.height * 0.12);
    final glow = Paint()
      ..color = AppConfig.sunnyYellow.withValues(alpha: 0.35);
    canvas.drawCircle(center, 44, glow);
    final core = Paint()..color = AppConfig.sunnyYellow;
    canvas.drawCircle(center, 30, core);
  }

  void _drawMoon(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.82, size.height * 0.14);
    final moonPaint = Paint()..color = AppConfig.sunnyYellow;
    canvas.drawCircle(center, 26, moonPaint);
    final cutPaint = Paint()..color = AppConfig.nightSky;
    canvas.drawCircle(center.translate(10, -6), 22, cutPaint);
  }

  void _drawStars(Canvas canvas, Size size) {
    final starPaint = Paint()..color = Colors.white.withValues(alpha: 0.85);
    const positions = [
      Offset(0.14, 0.12),
      Offset(0.32, 0.20),
      Offset(0.52, 0.10),
      Offset(0.64, 0.26),
      Offset(0.22, 0.34),
      Offset(0.88, 0.30),
    ];
    for (final p in positions) {
      canvas.drawCircle(
        Offset(size.width * p.dx, size.height * p.dy),
        3.2,
        starPaint,
      );
    }
  }

  void _drawCloud(Canvas canvas, Offset center, double scale) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.90);
    canvas.drawCircle(center, 20 * scale, paint);
    canvas.drawCircle(center.translate(-18 * scale, 6 * scale), 15 * scale, paint);
    canvas.drawCircle(center.translate(18 * scale, 6 * scale), 15 * scale, paint);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center.translate(0, 10 * scale),
          width: 52 * scale,
          height: 20 * scale,
        ),
        Radius.circular(10 * scale),
      ),
      paint,
    );
  }

  void _drawFlower(Canvas canvas, Offset center, Color petalColor) {
    final petalPaint = Paint()..color = petalColor;
    for (int i = 0; i < 5; i++) {
      final angle = (2 * math.pi / 5) * i;
      final offset = Offset(math.cos(angle) * 6, math.sin(angle) * 6);
      canvas.drawCircle(center + offset, 4, petalPaint);
    }
    canvas.drawCircle(center, 3.5, Paint()..color = AppConfig.carrotOrange);
  }

  @override
  bool shouldRepaint(covariant _HillPainter oldDelegate) =>
      oldDelegate.isNight != isNight;
}
