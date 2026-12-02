import 'dart:math';

import 'package:flutter/material.dart';

import '../models/tree_stats.dart';
import '../models/universes.dart';

/// L'arbre d'un enfant : sa taille suit le nombre de feuilles ; chaque feuille a la couleur
/// de son univers ; les fleurs (missions validées) et les fruits (univers terminés) s'y ajoutent.
class GrowingTree extends StatelessWidget {
  const GrowingTree({super.key, required this.stats, this.size = const Size(320, 320)});

  final TreeStats stats;
  final Size size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: '${stats.stageName} : ${stats.leaves} feuilles, ${stats.flowers} fleurs, ${stats.fruits} fruits',
      child: CustomPaint(size: size, painter: _TreePainter(stats)),
    );
  }
}

class _TreePainter extends CustomPainter {
  _TreePainter(this.stats);

  final TreeStats stats;

  @override
  void paint(Canvas canvas, Size size) {
    // Dessiné sur une grille de 320 x 320, mise à l'échelle.
    canvas.scale(size.width / 320, size.height / 320);
    canvas.drawOval(const Rect.fromLTWH(40, 296, 240, 20), Paint()..color = const Color(0xFFC9DDB2));
    final stage = stats.stage;
    if (stage == 0) {
      // La graine, dans la terre.
      canvas.drawOval(const Rect.fromLTWH(148, 286, 24, 16), Paint()..color = const Color(0xFF8B6B47));
      return;
    }
    final h = [0.0, 70.0, 130.0, 180.0, 220.0][stage];
    final trunkW = [0.0, 6.0, 12.0, 18.0, 24.0][stage];
    final top = 300 - h;
    canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(160 - trunkW / 2, top + h * 0.35, trunkW, h * 0.65),
            const Radius.circular(6)),
        Paint()..color = const Color(0xFF8B6B47));
    final crown = [0.0, 30.0, 62.0, 88.0, 112.0][stage];
    final cy = top + crown * 0.55;
    final green = Paint()..color = const Color(0xFF3FA36B);
    final dark = Paint()..color = const Color(0xFF2E8B57);
    canvas.drawCircle(Offset(160, cy), crown, green);
    if (stage >= 2) {
      canvas.drawCircle(Offset(160 - crown * 0.7, cy + crown * 0.35), crown * 0.6, dark);
      canvas.drawCircle(Offset(160 + crown * 0.7, cy + crown * 0.35), crown * 0.6, dark);
    }
    // Les feuilles : une par leçon, de la couleur de leur univers, toujours à la même place.
    final rnd = Random(7);
    final colors = <Color>[
      for (final e in stats.byUniverse.entries)
        for (var i = 0; i < e.value; i++) universeById(e.key).fg,
    ];
    Offset spot() {
      final a = rnd.nextDouble() * 2 * pi;
      final r = sqrt(rnd.nextDouble()) * crown * 0.95;
      return Offset(160 + cos(a) * r * 1.25, cy + sin(a) * r * 0.85);
    }

    for (final c in colors) {
      final o = spot();
      canvas.save();
      canvas.translate(o.dx, o.dy);
      canvas.rotate(rnd.nextDouble() * pi);
      canvas.drawOval(const Rect.fromLTWH(-7, -4, 14, 8), Paint()..color = c);
      canvas.restore();
    }
    for (var i = 0; i < stats.flowers; i++) {
      final o = spot();
      canvas.drawCircle(o, 8, Paint()..color = Colors.white);
      canvas.drawCircle(o, 3.5, Paint()..color = const Color(0xFFF5A524));
    }
    for (var i = 0; i < stats.fruits; i++) {
      final o = spot();
      canvas.drawCircle(o, 9, Paint()..color = const Color(0xFFE8705F));
    }
  }

  @override
  bool shouldRepaint(covariant _TreePainter oldDelegate) =>
      oldDelegate.stats.leaves != stats.leaves ||
      oldDelegate.stats.flowers != stats.flowers ||
      oldDelegate.stats.fruits != stats.fruits;
}
