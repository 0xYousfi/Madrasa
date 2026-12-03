import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../models/tree_stats.dart';
import '../models/universes.dart';

/// L'arbre d'un enfant : sa taille suit le nombre de feuilles ; chaque feuille a la couleur
/// de son univers ; les fleurs (missions validées) et les fruits (univers terminés) s'y ajoutent.
///
/// Avec [animated] : l'arbre se balance au vent (30 s, puis il se repose ; un toucher le
/// réveille) et les feuilles nouvelles depuis [seenLeaves] poussent sous les yeux de l'enfant.
class GrowingTree extends StatefulWidget {
  const GrowingTree({
    super.key,
    required this.stats,
    this.size = const Size(320, 320),
    this.animated = false,
    this.seenLeaves,
  });

  final TreeStats stats;
  final Size size;
  final bool animated;

  /// Feuilles déjà vues : celles d'après poussent (null : aucune ne pousse).
  final int? seenLeaves;

  @override
  State<GrowingTree> createState() => _GrowingTreeState();
}

class _GrowingTreeState extends State<GrowingTree> with TickerProviderStateMixin {
  late final AnimationController _wind =
      AnimationController(vsync: this, duration: const Duration(seconds: 6));
  late final AnimationController _grow =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1800), value: 1);
  Timer? _rest;
  late int _growFrom = widget.seenLeaves ?? widget.stats.leaves;
  bool _reduced = false;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = MediaQuery.of(context).disableAnimations;
    if (!widget.animated || _started) return;
    _started = true;
    if (_reduced) return;
    _breathe();
    if (_growFrom < widget.stats.leaves) {
      _grow.value = 0;
      Future.delayed(const Duration(milliseconds: 400), () {
        if (mounted) _grow.forward();
      });
    }
  }

  @override
  void didUpdateWidget(GrowingTree old) {
    super.didUpdateWidget(old);
    if (widget.animated && !_reduced && widget.stats.leaves > old.stats.leaves) {
      _growFrom = old.stats.leaves;
      _grow.forward(from: 0);
    }
  }

  /// Le vent souffle 30 secondes.
  void _breathe() {
    if (_reduced || !widget.animated) return;
    if (!_wind.isAnimating) _wind.repeat();
    _rest?.cancel();
    _rest = Timer(const Duration(seconds: 30), () {
      if (mounted) _wind.stop();
    });
  }

  @override
  void dispose() {
    _rest?.cancel();
    _wind.dispose();
    _grow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stats = widget.stats;
    return Semantics(
      image: true,
      label: '${stats.stageName} : ${stats.leaves} feuilles, ${stats.flowers} fleurs, ${stats.fruits} fruits',
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: _breathe,
        child: RepaintBoundary(
          child: CustomPaint(
            size: widget.size,
            painter: _TreePainter(
              stats,
              wind: widget.animated ? _wind : null,
              grow: widget.animated ? _grow : null,
              growFrom: _growFrom,
            ),
          ),
        ),
      ),
    );
  }
}

class _TreePainter extends CustomPainter {
  _TreePainter(this.stats, {this.wind, this.grow, this.growFrom = 0})
      : super(repaint: Listenable.merge([wind, grow]));

  final TreeStats stats;
  final Animation<double>? wind;
  final Animation<double>? grow;
  final int growFrom;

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
    // Le vent : la couronne se balance doucement autour du tronc.
    final w = (wind?.value ?? 0.0) * 2 * pi;
    canvas.translate(160, 300);
    canvas.rotate(sin(w) * 0.018);
    canvas.translate(-160, -300);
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

    final g = grow?.value ?? 1;
    for (var k = 0; k < colors.length; k++) {
      final o = spot();
      final angle = rnd.nextDouble() * pi;
      // Les nouvelles feuilles poussent l'une après l'autre.
      var scale = 1.0;
      if (k >= growFrom && g < 1) {
        final t = ((g - (k - growFrom) * 0.12) / 0.6).clamp(0.0, 1.0);
        scale = Curves.elasticOut.transform(t);
        if (t > 0 && t < 1) {
          canvas.drawCircle(o, 10 + 14 * t,
              Paint()..color = const Color(0xFFF5C451).withValues(alpha: 0.5 * (1 - t)));
        }
      }
      if (scale <= 0) continue;
      canvas.save();
      canvas.translate(o.dx, o.dy);
      canvas.rotate(angle + sin(w * 2 + k) * 0.18);
      canvas.scale(scale);
      canvas.drawOval(const Rect.fromLTWH(-7, -4, 14, 8), Paint()..color = colors[k]);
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
      oldDelegate.growFrom != growFrom ||
      oldDelegate.stats.leaves != stats.leaves ||
      oldDelegate.stats.flowers != stats.flowers ||
      oldDelegate.stats.fruits != stats.fruits;
}
