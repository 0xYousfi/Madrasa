import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Les dessins des jeux de l'esprit : des formes simples, dessinées dans le code.
enum GameShape { circle, square, triangle, star, heart, moon, drop, leaf }

class ShapePainter extends CustomPainter {
  const ShapePainter(this.shape, this.color);

  final GameShape shape;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final c = size.center(Offset.zero);
    final paint = Paint()..color = color;
    final r = s * 0.36;
    switch (shape) {
      case GameShape.circle:
        canvas.drawCircle(c, r, paint);
      case GameShape.square:
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: c, width: r * 1.7, height: r * 1.7),
            Radius.circular(r * 0.25)), paint);
      case GameShape.triangle:
        canvas.drawPath(
            Path()
              ..moveTo(c.dx, c.dy - r)
              ..lineTo(c.dx + r, c.dy + r * 0.8)
              ..lineTo(c.dx - r, c.dy + r * 0.8)
              ..close(),
            paint);
      case GameShape.star:
        final p = Path();
        for (var k = 0; k < 10; k++) {
          final a = -math.pi / 2 + k * math.pi / 5;
          final d = k.isEven ? r : r * 0.45;
          final o = c + Offset(math.cos(a), math.sin(a)) * d;
          if (k == 0) {
            p.moveTo(o.dx, o.dy);
          } else {
            p.lineTo(o.dx, o.dy);
          }
        }
        canvas.drawPath(p..close(), paint);
      case GameShape.heart:
        canvas.drawPath(
            Path()
              ..moveTo(c.dx, c.dy + r)
              ..cubicTo(c.dx - r * 1.6, c.dy - r * 0.1, c.dx - r * 0.8, c.dy - r * 1.4, c.dx, c.dy - r * 0.5)
              ..cubicTo(c.dx + r * 0.8, c.dy - r * 1.4, c.dx + r * 1.6, c.dy - r * 0.1, c.dx, c.dy + r),
            paint);
      case GameShape.moon:
        canvas.drawPath(
            Path.combine(
              PathOperation.difference,
              Path()..addOval(Rect.fromCircle(center: c, radius: r)),
              Path()..addOval(Rect.fromCircle(center: c + Offset(r * 0.45, -r * 0.25), radius: r * 0.85)),
            ),
            paint);
      case GameShape.drop:
        canvas.drawPath(
            Path()
              ..moveTo(c.dx, c.dy - r * 1.1)
              ..quadraticBezierTo(c.dx + r * 1.1, c.dy + r * 0.1, c.dx, c.dy + r)
              ..quadraticBezierTo(c.dx - r * 1.1, c.dy + r * 0.1, c.dx, c.dy - r * 1.1),
            paint);
      case GameShape.leaf:
        canvas.save();
        canvas.translate(c.dx, c.dy);
        canvas.rotate(-0.6);
        canvas.drawPath(
            Path()
              ..moveTo(0, -r * 1.1)
              ..quadraticBezierTo(r * 0.9, 0, 0, r * 1.1)
              ..quadraticBezierTo(-r * 0.9, 0, 0, -r * 1.1),
            paint);
        canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant ShapePainter old) => old.shape != shape || old.color != color;
}

/// Une datte (ou un caillou, si [stone]) vue de face.
void paintDate(Canvas canvas, Offset c, double r, {bool stone = false, Color stoneColor = const Color(0xFF9AA0A6)}) {
  if (stone) {
    canvas.drawOval(Rect.fromCenter(center: c, width: r * 2.1, height: r * 1.6), Paint()..color = stoneColor);
    canvas.drawOval(Rect.fromCenter(center: c + Offset(-r * 0.35, -r * 0.3), width: r * 0.6, height: r * 0.35),
        Paint()..color = Colors.white.withValues(alpha: 0.35));
    return;
  }
  canvas.drawOval(Rect.fromCenter(center: c, width: r * 1.3, height: r * 2.1), Paint()..color = const Color(0xFF7A3B1E));
  canvas.drawOval(Rect.fromCenter(center: c + Offset(-r * 0.2, -r * 0.3), width: r * 0.35, height: r * 0.9),
      Paint()..color = const Color(0xFFA0582E));
}
