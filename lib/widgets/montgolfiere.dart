import 'package:flutter/material.dart';

/// La petite montgolfière en patchwork de « Je me souviens » (corail, beurre, menthe).
/// Dessinée dans le code, sur 74 × 100.
class Montgolfiere extends StatelessWidget {
  const Montgolfiere({super.key, this.height = 30});

  final double height;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size(height * 0.74, height), painter: const _MontgolfierePainter());
}

class _MontgolfierePainter extends CustomPainter {
  const _MontgolfierePainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 74, size.height / 100);
    final enveloppe = Path()
      ..moveTo(37, 4)
      ..cubicTo(14, 4, 4, 22, 4, 37)
      ..cubicTo(4, 53, 22, 63, 29, 73)
      ..lineTo(45, 73)
      ..cubicTo(52, 63, 70, 53, 70, 37)
      ..cubicTo(70, 22, 60, 4, 37, 4)
      ..close();
    canvas.save();
    canvas.clipPath(enveloppe);
    canvas.drawRect(const Rect.fromLTWH(0, 0, 74, 80), Paint()..color = const Color(0xFFFFF6E6));
    canvas.drawPath(
        Path()
          ..moveTo(37, 4)
          ..cubicTo(22, 10, 16, 40, 29, 73)
          ..lineTo(18, 73)
          ..cubicTo(6, 56, 2, 30, 37, 4)
          ..close(),
        Paint()..color = const Color(0xFFF7A072));
    canvas.drawPath(
        Path()
          ..moveTo(37, 4)
          ..cubicTo(52, 10, 58, 40, 45, 73)
          ..lineTo(56, 73)
          ..cubicTo(68, 56, 72, 30, 37, 4)
          ..close(),
        Paint()..color = const Color(0xFF9ED9C0));
    canvas.drawPath(
        Path()
          ..moveTo(37, 4)
          ..cubicTo(30, 14, 28, 44, 33, 73)
          ..lineTo(41, 73)
          ..cubicTo(46, 44, 44, 14, 37, 4)
          ..close(),
        Paint()..color = const Color(0xFFFFE08A));
    canvas.drawOval(const Rect.fromLTWH(14, 8, 16, 24), Paint()..color = const Color(0x59FFFFFF));
    canvas.restore();
    canvas.drawPath(
        enveloppe,
        Paint()
          ..color = const Color(0xFFE08A5A)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3);
    final corde = Paint()
      ..color = const Color(0xFF8A5A2C)
      ..strokeWidth = 4;
    canvas.drawLine(const Offset(29, 73), const Offset(31, 84), corde);
    canvas.drawLine(const Offset(45, 73), const Offset(43, 84), corde);
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(26, 84, 22, 14), const Radius.circular(3)),
        Paint()..color = const Color(0xFFB07A10));
  }

  @override
  bool shouldRepaint(covariant _MontgolfierePainter old) => false;
}
