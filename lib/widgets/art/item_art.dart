import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../config/app_config.dart';
import '../../models/daily_challenge.dart';
import '../../models/room_item.dart';

class CarrotGraphic extends StatelessWidget {
  final double size;

  const CarrotGraphic({super.key, this.size = 48});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _CarrotPainter()),
    );
  }
}

class _CarrotPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    // Green leafy top
    final leafPaint = Paint()..color = AppConfig.meadowGreen;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(s * 0.44, s * 0.20), width: s * 0.16, height: s * 0.26),
      leafPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(s * 0.56, s * 0.20), width: s * 0.16, height: s * 0.26),
      leafPaint,
    );

    // Orange carrot body
    final body = Path()
      ..moveTo(s * 0.30, s * 0.32)
      ..quadraticBezierTo(s * 0.50, s * 0.24, s * 0.70, s * 0.32)
      ..lineTo(s * 0.52, s * 0.90)
      ..quadraticBezierTo(s * 0.50, s * 0.94, s * 0.48, s * 0.90)
      ..close();
    canvas.drawPath(body, Paint()..color = AppConfig.carrotOrange);

    // Subtle ridge lines
    final ridge = Paint()
      ..color = Colors.white.withValues(alpha: 0.4)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(s * 0.42, s * 0.44), Offset(s * 0.54, s * 0.44), ridge);
    canvas.drawLine(Offset(s * 0.45, s * 0.60), Offset(s * 0.55, s * 0.60), ridge);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class RoomItemGraphic extends StatelessWidget {
  final RoomItemType type;
  final double size;

  const RoomItemGraphic({
    super.key,
    required this.type,
    this.size = 76,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _RoomItemPainter(type)),
    );
  }
}

class _RoomItemPainter extends CustomPainter {
  final RoomItemType type;

  const _RoomItemPainter(this.type);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    switch (type) {
      case RoomItemType.bed:
        // Cozy pet cushion bed
        canvas.drawOval(
          Rect.fromCenter(center: Offset(s * 0.5, s * 0.62), width: s * 0.84, height: s * 0.42),
          Paint()..color = AppConfig.skyBlue,
        );
        canvas.drawOval(
          Rect.fromCenter(center: Offset(s * 0.5, s * 0.60), width: s * 0.62, height: s * 0.26),
          Paint()..color = AppConfig.sunnyYellow,
        );
        break;
      case RoomItemType.bowl:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(s * 0.5, s * 0.66), width: s * 0.66, height: s * 0.28),
            Radius.circular(s * 0.12),
          ),
          Paint()..color = AppConfig.carrotOrange,
        );
        canvas.drawOval(
          Rect.fromCenter(center: Offset(s * 0.5, s * 0.54), width: s * 0.56, height: s * 0.16),
          Paint()..color = AppConfig.warmBrown,
        );
        break;
      case RoomItemType.plant:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(s * 0.5, s * 0.72), width: s * 0.40, height: s * 0.34),
            Radius.circular(s * 0.06),
          ),
          Paint()..color = AppConfig.carrotOrange,
        );
        final leaf = Paint()..color = AppConfig.meadowGreen;
        canvas.drawOval(
          Rect.fromCenter(center: Offset(s * 0.38, s * 0.42), width: s * 0.24, height: s * 0.36),
          leaf,
        );
        canvas.drawOval(
          Rect.fromCenter(center: Offset(s * 0.62, s * 0.42), width: s * 0.24, height: s * 0.36),
          leaf,
        );
        canvas.drawOval(
          Rect.fromCenter(center: Offset(s * 0.50, s * 0.34), width: s * 0.22, height: s * 0.40),
          Paint()..color = AppConfig.deepMeadow,
        );
        break;
      case RoomItemType.ball:
        canvas.drawCircle(
          Offset(s * 0.5, s * 0.55),
          s * 0.28,
          Paint()..color = AppConfig.sunnyYellow,
        );
        canvas.drawArc(
          Rect.fromCenter(center: Offset(s * 0.5, s * 0.55), width: s * 0.56, height: s * 0.56),
          -0.6,
          1.4,
          true,
          Paint()..color = AppConfig.skyBlue,
        );
        canvas.drawCircle(
          Offset(s * 0.42, s * 0.46),
          s * 0.06,
          Paint()..color = Colors.white.withValues(alpha: 0.7),
        );
        break;
      case RoomItemType.rug:
        canvas.drawOval(
          Rect.fromCenter(center: Offset(s * 0.5, s * 0.62), width: s * 0.90, height: s * 0.42),
          Paint()..color = AppConfig.softPink,
        );
        canvas.drawOval(
          Rect.fromCenter(center: Offset(s * 0.5, s * 0.62), width: s * 0.64, height: s * 0.28),
          Paint()..color = AppConfig.sunnyYellow,
        );
        canvas.drawOval(
          Rect.fromCenter(center: Offset(s * 0.5, s * 0.62), width: s * 0.36, height: s * 0.14),
          Paint()..color = AppConfig.skyBlue,
        );
        break;
      case RoomItemType.lamp:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(s * 0.5, s * 0.62), width: s * 0.12, height: s * 0.42),
            Radius.circular(s * 0.04),
          ),
          Paint()..color = AppConfig.warmBrown,
        );
        canvas.drawOval(
          Rect.fromCenter(center: Offset(s * 0.5, s * 0.82), width: s * 0.36, height: s * 0.12),
          Paint()..color = AppConfig.warmBrown,
        );
        final shade = Path()
          ..moveTo(s * 0.30, s * 0.22)
          ..lineTo(s * 0.70, s * 0.22)
          ..lineTo(s * 0.80, s * 0.46)
          ..lineTo(s * 0.20, s * 0.46)
          ..close();
        canvas.drawPath(shade, Paint()..color = AppConfig.sunnyYellow);
        break;
      case RoomItemType.carrotPlush:
        const CarrotGraphic(size: 64);
        _CarrotPainter().paint(canvas, size);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _RoomItemPainter oldDelegate) =>
      oldDelegate.type != type;
}

class StickerGraphic extends StatelessWidget {
  final StickerType type;
  final double size;
  final bool earned;

  const StickerGraphic({
    super.key,
    required this.type,
    this.size = 64,
    this.earned = true,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: earned ? 1.0 : 0.32,
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _StickerPainter(type)),
      ),
    );
  }
}

class _StickerPainter extends CustomPainter {
  final StickerType type;

  const _StickerPainter(this.type);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    // White sticker backing circle
    canvas.drawCircle(
      Offset(s * 0.5, s * 0.5),
      s * 0.46,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      Offset(s * 0.5, s * 0.5),
      s * 0.46,
      Paint()
        ..color = AppConfig.sunnyYellow
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    switch (type) {
      case StickerType.goldenBone:
        final bonePaint = Paint()..color = AppConfig.sunnyYellow;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(s * 0.5, s * 0.5), width: s * 0.44, height: s * 0.14),
            Radius.circular(s * 0.06),
          ),
          bonePaint,
        );
        for (final pos in [
          Offset(s * 0.28, s * 0.43),
          Offset(s * 0.28, s * 0.57),
          Offset(s * 0.72, s * 0.43),
          Offset(s * 0.72, s * 0.57),
        ]) {
          canvas.drawCircle(pos, s * 0.075, bonePaint);
        }
        break;
      case StickerType.pinkButterfly:
        final wing = Paint()..color = AppConfig.softPink;
        canvas.drawOval(
          Rect.fromCenter(center: Offset(s * 0.36, s * 0.44), width: s * 0.24, height: s * 0.30),
          wing,
        );
        canvas.drawOval(
          Rect.fromCenter(center: Offset(s * 0.64, s * 0.44), width: s * 0.24, height: s * 0.30),
          wing,
        );
        canvas.drawOval(
          Rect.fromCenter(center: Offset(s * 0.38, s * 0.62), width: s * 0.18, height: s * 0.22),
          Paint()..color = AppConfig.sunnyYellow,
        );
        canvas.drawOval(
          Rect.fromCenter(center: Offset(s * 0.62, s * 0.62), width: s * 0.18, height: s * 0.22),
          Paint()..color = AppConfig.sunnyYellow,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(s * 0.5, s * 0.52), width: s * 0.08, height: s * 0.40),
            Radius.circular(s * 0.04),
          ),
          Paint()..color = AppConfig.warmBrown,
        );
        break;
      case StickerType.rainbowStar:
        final path = Path();
        for (int i = 0; i < 10; i++) {
          final r = i.isEven ? s * 0.30 : s * 0.13;
          final a = -math.pi / 2 + i * math.pi / 5;
          final p = Offset(s * 0.5 + math.cos(a) * r, s * 0.52 + math.sin(a) * r);
          if (i == 0) {
            path.moveTo(p.dx, p.dy);
          } else {
            path.lineTo(p.dx, p.dy);
          }
        }
        path.close();
        canvas.drawPath(path, Paint()..color = AppConfig.sunnyYellow);
        break;
      case StickerType.happyCarrot:
        canvas.save();
        canvas.translate(s * 0.16, s * 0.16);
        canvas.scale(0.68);
        _CarrotPainter().paint(canvas, size);
        canvas.restore();
        break;
      case StickerType.cozyMoon:
        canvas.drawCircle(
          Offset(s * 0.50, s * 0.50),
          s * 0.24,
          Paint()..color = AppConfig.sunnyYellow,
        );
        canvas.drawCircle(
          Offset(s * 0.59, s * 0.44),
          s * 0.20,
          Paint()..color = Colors.white,
        );
        break;
      case StickerType.sunnyFlower:
        final petal = Paint()..color = AppConfig.meadowGreen;
        for (int i = 0; i < 6; i++) {
          final a = i * math.pi / 3;
          canvas.drawCircle(
            Offset(s * 0.5 + math.cos(a) * s * 0.18, s * 0.5 + math.sin(a) * s * 0.18),
            s * 0.11,
            petal,
          );
        }
        canvas.drawCircle(
          Offset(s * 0.5, s * 0.5),
          s * 0.13,
          Paint()..color = AppConfig.carrotOrange,
        );
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _StickerPainter oldDelegate) =>
      oldDelegate.type != type;
}
