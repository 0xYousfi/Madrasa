import 'package:flutter/material.dart';

import '../theme.dart';

/// Illustration d'une leçon, choisie par son nom (champ `situation.illustration`).
/// Règle : jamais de visage des prophètes ni des personnes pieuses.
class LessonIllustration extends StatelessWidget {
  const LessonIllustration({super.key, required this.name, required this.alt});

  final String name;
  final String alt;

  @override
  Widget build(BuildContext context) {
    final painter = _painters[name];
    return Semantics(
      label: alt,
      image: true,
      child: AspectRatio(
        aspectRatio: 350 / 150,
        child: painter != null ? CustomPaint(painter: painter) : const _Placeholder(),
      ),
    );
  }
}

final Map<String, CustomPainter> _painters = {
  'vase_casse': _BrokenVasePainter(),
};

class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF1F4F2),
      alignment: Alignment.center,
      child: const Icon(Icons.image_outlined, size: 40, color: AppColors.line),
    );
  }
}

class _BrokenVasePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Grille de dessin 350 x 150.
    canvas.scale(size.width / 350, size.height / 150);
    Paint p(int c) => Paint()..color = Color(c);

    canvas.drawRect(const Rect.fromLTWH(0, 0, 350, 150), p(0xFFFFF6E8));
    canvas.drawRect(const Rect.fromLTWH(0, 112, 350, 38), p(0xFFEBD9BF));

    // Fenêtre
    final frame = Paint()
      ..color = const Color(0xFFB48A5A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    final window =
        RRect.fromRectAndRadius(const Rect.fromLTWH(28, 22, 70, 52), const Radius.circular(6));
    canvas.drawRRect(window, p(0xFFCFE6F5));
    canvas.drawRRect(window, frame);
    canvas.drawLine(const Offset(63, 22), const Offset(63, 74), frame..strokeWidth = 3);

    // Table et plante
    final wood = p(0xFFA0673E);
    canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(170, 76, 120, 10), const Radius.circular(4)),
        wood);
    canvas.drawRect(const Rect.fromLTWH(180, 86, 8, 30), wood);
    canvas.drawRect(const Rect.fromLTWH(272, 86, 8, 30), wood);
    canvas.drawRect(const Rect.fromLTWH(214, 58, 4, 18), p(0xFF5DB383));
    canvas.drawOval(const Rect.fromLTWH(208, 48, 16, 12), p(0xFF7CC59A));

    // Morceaux du vase
    Path tri(double x1, double y1, double x2, double y2, double x3, double y3) => Path()
      ..moveTo(x1, y1)
      ..lineTo(x2, y2)
      ..lineTo(x3, y3)
      ..close();
    canvas.drawPath(tri(118, 134, 132, 116, 142, 132), p(0xFF5B8FD1));
    canvas.drawPath(tri(140, 136, 158, 122, 164, 136), p(0xFF4677B8));
    canvas.drawPath(tri(100, 140, 110, 130, 122, 140), p(0xFF6FA3E0));
    canvas.drawCircle(const Offset(128, 104), 4, p(0xFFE86A6A));
    canvas.drawCircle(const Offset(146, 110), 3, p(0xFFF5A524));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
