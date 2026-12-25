import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../config/app_config.dart';
import '../../models/pet.dart';

class PetAvatar extends StatefulWidget {
  final PetType type;
  final double size;
  final PetActivity activity;
  final bool isSleeping;

  const PetAvatar({
    super.key,
    required this.type,
    this.size = 130,
    this.activity = PetActivity.idle,
    this.isSleeping = false,
  });

  @override
  State<PetAvatar> createState() => _PetAvatarState();
}

class _PetAvatarState extends State<PetAvatar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        final isActive = widget.activity != PetActivity.idle;
        final bob = widget.isSleeping
            ? math.sin(t * math.pi) * 2.0
            : math.sin(t * math.pi) * (isActive ? 7.0 : 4.0);

        return RepaintBoundary(
          child: SizedBox(
            width: widget.size,
            height: widget.size,
            child: Transform.translate(
              offset: Offset(0, -bob),
              child: CustomPaint(
                painter: _PetPainter(
                  type: widget.type,
                  activity: widget.activity,
                  isSleeping: widget.isSleeping,
                  animValue: t,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PetPainter extends CustomPainter {
  final PetType type;
  final PetActivity activity;
  final bool isSleeping;
  final double animValue;

  const _PetPainter({
    required this.type,
    required this.activity,
    required this.isSleeping,
    required this.animValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final cx = s * 0.5;
    final cy = s * 0.56;

    // Ground shadow
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, s * 0.89),
        width: s * 0.52,
        height: s * 0.11,
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.12),
    );

    switch (type) {
      case PetType.bello:
        _paintBello(canvas, s, cx, cy);
        break;
      case PetType.luna:
        _paintLuna(canvas, s, cx, cy);
        break;
      case PetType.hoppel:
        _paintHoppel(canvas, s, cx, cy);
        break;
    }

    if (activity == PetActivity.bathing) {
      _paintBubbles(canvas, s);
    } else if (activity == PetActivity.eating) {
      _paintHappyHearts(canvas, s);
    } else if (isSleeping || activity == PetActivity.sleeping) {
      _paintZzz(canvas, s);
    }
  }

  void _paintBello(Canvas canvas, double s, double cx, double cy) {
    final fur = Paint()..color = const Color(0xFFE9A85B);
    final belly = Paint()..color = const Color(0xFFFFE5BE);
    final earPaint = Paint()..color = const Color(0xFFB56E2E);

    // Wagging tail
    final wag = math.sin(animValue * math.pi * 2) * 0.25;
    canvas.save();
    canvas.translate(cx + s * 0.20, cy + s * 0.16);
    canvas.rotate(-0.4 + wag);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, -s * 0.04, s * 0.16, s * 0.08),
        Radius.circular(s * 0.04),
      ),
      earPaint,
    );
    canvas.restore();

    // Body
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, cy + s * 0.14),
        width: s * 0.44,
        height: s * 0.36,
      ),
      fur,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, cy + s * 0.16),
        width: s * 0.26,
        height: s * 0.24,
      ),
      belly,
    );

    // Collar
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, cy + s * 0.01),
          width: s * 0.28,
          height: s * 0.06,
        ),
        Radius.circular(s * 0.03),
      ),
      Paint()..color = AppConfig.carrotOrange,
    );

    // Floppy ears
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx - s * 0.21, cy - s * 0.08),
        width: s * 0.14,
        height: s * 0.24,
      ),
      earPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx + s * 0.21, cy - s * 0.08),
        width: s * 0.14,
        height: s * 0.24,
      ),
      earPaint,
    );

    // Head
    canvas.drawCircle(Offset(cx, cy - s * 0.12), s * 0.22, fur);
    // Snout
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, cy - s * 0.06),
        width: s * 0.20,
        height: s * 0.13,
      ),
      belly,
    );

    _paintFace(
      canvas,
      s,
      cx,
      cy - s * 0.13,
      noseOffsetY: s * 0.04,
      noseColor: AppConfig.warmBrown,
    );

    // Paws
    canvas.drawCircle(Offset(cx - s * 0.12, cy + s * 0.29), s * 0.06, belly);
    canvas.drawCircle(Offset(cx + s * 0.12, cy + s * 0.29), s * 0.06, belly);
  }

  void _paintLuna(Canvas canvas, double s, double cx, double cy) {
    final fur = Paint()..color = const Color(0xFF9EA6C8);
    final cream = Paint()..color = const Color(0xFFF6F6FC);
    final pink = Paint()..color = AppConfig.softPink;

    // Curled tail
    final tailPath = Path()
      ..moveTo(cx + s * 0.18, cy + s * 0.22)
      ..quadraticBezierTo(
        cx + s * 0.36,
        cy + s * 0.12,
        cx + s * 0.28,
        cy - s * 0.02,
      );
    canvas.drawPath(
      tailPath,
      Paint()
        ..color = fur.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.07
        ..strokeCap = StrokeCap.round,
    );

    // Body
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, cy + s * 0.14),
        width: s * 0.40,
        height: s * 0.34,
      ),
      fur,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, cy + s * 0.16),
        width: s * 0.22,
        height: s * 0.22,
      ),
      cream,
    );

    // Collar + bell
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, cy + s * 0.01),
          width: s * 0.24,
          height: s * 0.05,
        ),
        Radius.circular(s * 0.03),
      ),
      Paint()..color = AppConfig.skyBlue,
    );
    canvas.drawCircle(
      Offset(cx, cy + s * 0.05),
      s * 0.035,
      Paint()..color = AppConfig.sunnyYellow,
    );

    // Pointy ears
    final leftEar = Path()
      ..moveTo(cx - s * 0.18, cy - s * 0.20)
      ..lineTo(cx - s * 0.21, cy - s * 0.39)
      ..lineTo(cx - s * 0.04, cy - s * 0.28)
      ..close();
    final rightEar = Path()
      ..moveTo(cx + s * 0.18, cy - s * 0.20)
      ..lineTo(cx + s * 0.21, cy - s * 0.39)
      ..lineTo(cx + s * 0.04, cy - s * 0.28)
      ..close();
    canvas.drawPath(leftEar, fur);
    canvas.drawPath(rightEar, fur);

    // Inner pink ears
    canvas.drawCircle(Offset(cx - s * 0.14, cy - s * 0.29), s * 0.04, pink);
    canvas.drawCircle(Offset(cx + s * 0.14, cy - s * 0.29), s * 0.04, pink);

    // Head
    canvas.drawCircle(Offset(cx, cy - s * 0.12), s * 0.21, fur);

    _paintFace(
      canvas,
      s,
      cx,
      cy - s * 0.13,
      noseOffsetY: s * 0.035,
      noseColor: AppConfig.softPink,
    );

    // Whiskers
    final whisker = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..strokeWidth = 2;
    canvas.drawLine(
      Offset(cx - s * 0.10, cy - s * 0.08),
      Offset(cx - s * 0.25, cy - s * 0.10),
      whisker,
    );
    canvas.drawLine(
      Offset(cx - s * 0.10, cy - s * 0.05),
      Offset(cx - s * 0.25, cy - s * 0.04),
      whisker,
    );
    canvas.drawLine(
      Offset(cx + s * 0.10, cy - s * 0.08),
      Offset(cx + s * 0.25, cy - s * 0.10),
      whisker,
    );
    canvas.drawLine(
      Offset(cx + s * 0.10, cy - s * 0.05),
      Offset(cx + s * 0.25, cy - s * 0.04),
      whisker,
    );

    // Paws
    canvas.drawCircle(Offset(cx - s * 0.11, cy + s * 0.29), s * 0.055, cream);
    canvas.drawCircle(Offset(cx + s * 0.11, cy + s * 0.29), s * 0.055, cream);
  }

  void _paintHoppel(Canvas canvas, double s, double cx, double cy) {
    final fur = Paint()..color = const Color(0xFFFFF8EE);
    final outline = Paint()
      ..color = const Color(0xFFE6D5C3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final pink = Paint()..color = AppConfig.softPink;

    // Fluffy tail
    canvas.drawCircle(Offset(cx + s * 0.22, cy + s * 0.20), s * 0.075, fur);

    // Tall ears
    final earTilt = math.sin(animValue * math.pi) * 0.06;
    canvas.save();
    canvas.translate(cx - s * 0.10, cy - s * 0.26);
    canvas.rotate(-0.12 - earTilt);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(0, -s * 0.12), width: s * 0.11, height: s * 0.28),
      fur,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(0, -s * 0.11), width: s * 0.055, height: s * 0.18),
      pink,
    );
    canvas.restore();

    canvas.save();
    canvas.translate(cx + s * 0.10, cy - s * 0.26);
    canvas.rotate(0.12 + earTilt);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(0, -s * 0.12), width: s * 0.11, height: s * 0.28),
      fur,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(0, -s * 0.11), width: s * 0.055, height: s * 0.18),
      pink,
    );
    canvas.restore();

    // Body
    final bodyRect = Rect.fromCenter(
      center: Offset(cx, cy + s * 0.14),
      width: s * 0.42,
      height: s * 0.35,
    );
    canvas.drawOval(bodyRect, fur);
    canvas.drawOval(bodyRect, outline);

    // Scarf
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, cy + s * 0.01),
          width: s * 0.26,
          height: s * 0.06,
        ),
        Radius.circular(s * 0.03),
      ),
      Paint()..color = AppConfig.meadowGreen,
    );

    // Head
    final headCenter = Offset(cx, cy - s * 0.11);
    canvas.drawCircle(headCenter, s * 0.21, fur);
    canvas.drawCircle(headCenter, s * 0.21, outline);

    // Rosy cheeks
    canvas.drawCircle(
      Offset(cx - s * 0.12, cy - s * 0.07),
      s * 0.038,
      Paint()..color = AppConfig.softPink.withValues(alpha: 0.45),
    );
    canvas.drawCircle(
      Offset(cx + s * 0.12, cy - s * 0.07),
      s * 0.038,
      Paint()..color = AppConfig.softPink.withValues(alpha: 0.45),
    );

    _paintFace(
      canvas,
      s,
      cx,
      cy - s * 0.12,
      noseOffsetY: s * 0.03,
      noseColor: AppConfig.softPink,
    );

    // Paws
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx - s * 0.11, cy + s * 0.29),
        width: s * 0.12,
        height: s * 0.08,
      ),
      fur,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx + s * 0.11, cy + s * 0.29),
        width: s * 0.12,
        height: s * 0.08,
      ),
      fur,
    );
  }

  void _paintFace(
    Canvas canvas,
    double s,
    double cx,
    double eyeY, {
    required double noseOffsetY,
    required Color noseColor,
  }) {
    final eyePaint = Paint()..color = AppConfig.warmBrown;
    final closedEye = Paint()
      ..color = AppConfig.warmBrown
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;

    if (isSleeping || activity == PetActivity.sleeping) {
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(cx - s * 0.075, eyeY),
          width: s * 0.06,
          height: s * 0.04,
        ),
        0,
        math.pi,
        false,
        closedEye,
      );
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(cx + s * 0.075, eyeY),
          width: s * 0.06,
          height: s * 0.04,
        ),
        0,
        math.pi,
        false,
        closedEye,
      );
    } else {
      canvas.drawCircle(Offset(cx - s * 0.075, eyeY), s * 0.028, eyePaint);
      canvas.drawCircle(Offset(cx + s * 0.075, eyeY), s * 0.028, eyePaint);
      final shine = Paint()..color = Colors.white;
      canvas.drawCircle(Offset(cx - s * 0.083, eyeY - s * 0.01), s * 0.01, shine);
      canvas.drawCircle(Offset(cx + s * 0.067, eyeY - s * 0.01), s * 0.01, shine);
    }

    // Nose
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, eyeY + noseOffsetY),
        width: s * 0.055,
        height: s * 0.04,
      ),
      Paint()..color = noseColor,
    );

    // Smile
    final smilePaint = Paint()
      ..color = AppConfig.warmBrown
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    if (activity == PetActivity.eating) {
      canvas.drawCircle(
        Offset(cx, eyeY + noseOffsetY + s * 0.045),
        s * 0.028,
        Paint()..color = AppConfig.softPink,
      );
    } else if (!isSleeping) {
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(cx, eyeY + noseOffsetY + s * 0.025),
          width: s * 0.08,
          height: s * 0.05,
        ),
        0.15,
        math.pi - 0.3,
        false,
        smilePaint,
      );
    }
  }

  void _paintBubbles(Canvas canvas, double s) {
    final bubbleFill = Paint()
      ..color = AppConfig.skyBlue.withValues(alpha: 0.32);
    final bubbleStroke = Paint()
      ..color = Colors.white.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final lift = animValue * s * 0.08;
    final spots = [
      (Offset(s * 0.18, s * 0.34 - lift), s * 0.065),
      (Offset(s * 0.82, s * 0.28 - lift * 0.8), s * 0.055),
      (Offset(s * 0.24, s * 0.66 - lift * 0.6), s * 0.048),
      (Offset(s * 0.78, s * 0.62 - lift), s * 0.07),
    ];
    for (final (center, radius) in spots) {
      canvas.drawCircle(center, radius, bubbleFill);
      canvas.drawCircle(center, radius, bubbleStroke);
    }
  }

  void _paintHappyHearts(Canvas canvas, double s) {
    final heartPaint = Paint()..color = AppConfig.softPink;
    final lift = animValue * s * 0.07;
    for (final offset in [
      Offset(s * 0.20, s * 0.26 - lift),
      Offset(s * 0.80, s * 0.22 - lift * 0.7),
    ]) {
      canvas.drawCircle(offset.translate(-4, 0), 5, heartPaint);
      canvas.drawCircle(offset.translate(4, 0), 5, heartPaint);
      final tri = Path()
        ..moveTo(offset.dx - 9, offset.dy + 1)
        ..lineTo(offset.dx + 9, offset.dy + 1)
        ..lineTo(offset.dx, offset.dy + 11)
        ..close();
      canvas.drawPath(tri, heartPaint);
    }
  }

  void _paintZzz(Canvas canvas, double s) {
    final lift = animValue * s * 0.06;
    final painter = TextPainter(
      text: const TextSpan(
        text: 'Z z',
        style: TextStyle(
          color: AppConfig.sunnyYellow,
          fontWeight: FontWeight.bold,
          fontSize: 22,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, Offset(s * 0.70, s * 0.14 - lift));
  }

  @override
  bool shouldRepaint(covariant _PetPainter oldDelegate) =>
      oldDelegate.type != type ||
      oldDelegate.activity != activity ||
      oldDelegate.isSleeping != isSleeping ||
      oldDelegate.animValue != animValue;
}
