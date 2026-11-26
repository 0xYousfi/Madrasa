import 'package:flutter/material.dart';

/// L'arbre des bonnes actions, dessiné en formes simples.
class TreeIllustration extends StatelessWidget {
  const TreeIllustration({super.key, required this.flowers, this.size = const Size(92, 104)});

  final int flowers;
  final Size size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CustomPaint(size: size, painter: _TreePainter(flowers)),
    );
  }
}

class _TreePainter extends CustomPainter {
  _TreePainter(this.flowers);

  final int flowers;

  @override
  void paint(Canvas canvas, Size size) {
    // Dessiné sur une grille de 92 x 104, mise à l'échelle.
    canvas.scale(size.width / 92, size.height / 104);
    final trunk = Paint()..color = const Color(0xFF8A5A3B);
    final light = Paint()..color = const Color(0xFF7CC59A);
    final dark = Paint()..color = const Color(0xFF5DB383);
    final flower = Paint()..color = const Color(0xFFF5A524);
    final ground = Paint()..color = const Color(0xFFC9DCCF);

    canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(41, 62, 10, 38), const Radius.circular(4)),
        trunk);
    canvas.drawCircle(const Offset(46, 40), 30, light);
    canvas.drawCircle(const Offset(26, 52), 18, dark);
    canvas.drawCircle(const Offset(66, 52), 18, dark);

    const spots = [Offset(36, 30), Offset(60, 26), Offset(50, 48), Offset(24, 50), Offset(68, 50)];
    for (var i = 0; i < flowers && i < spots.length; i++) {
      canvas.drawCircle(spots[i], 5, flower);
    }
    canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(10, 98, 72, 5), const Radius.circular(2.5)),
        ground);
  }

  @override
  bool shouldRepaint(covariant _TreePainter oldDelegate) => oldDelegate.flowers != flowers;
}
