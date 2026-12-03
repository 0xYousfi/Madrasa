import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';

/// Petites animations de la leçon, dessinées dans le code (aucun fichier).
/// Toutes s'effacent si le téléphone demande de réduire les animations.

/// Des étoiles jaillissent autour de [child] quand [active] devient vrai (bonne réponse).
class StarBurst extends StatefulWidget {
  const StarBurst({super.key, required this.active, required this.child});

  final bool active;
  final Widget child;

  @override
  State<StarBurst> createState() => _StarBurstState();
}

class _StarBurstState extends State<StarBurst> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  @override
  void didUpdateWidget(StarBurst old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active && !MediaQuery.of(context).disableAnimations) {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(painter: _StarsPainter(_c)),
          ),
        ),
      ],
    );
  }
}

class _StarsPainter extends CustomPainter {
  _StarsPainter(this.t) : super(repaint: t);

  final Animation<double> t;

  @override
  void paint(Canvas canvas, Size size) {
    final v = t.value;
    if (v <= 0 || v >= 1) return;
    final ease = Curves.easeOutCubic.transform(v);
    final fade = v < 0.6 ? 1.0 : (1 - v) / 0.4;
    final c = size.center(Offset.zero);
    for (var i = 0; i < 10; i++) {
      final a = i * 2 * math.pi / 10 + 0.3;
      final reach = Offset(math.cos(a) * (size.width / 2 + 18), math.sin(a) * (size.height / 2 + 22));
      final o = c + reach * (0.35 + 0.65 * ease);
      final color = (i.isEven ? AppColors.sun : const Color(0xFF3FA36B)).withValues(alpha: fade);
      _star(canvas, o, i.isEven ? 7 : 5, v * 3 + i, Paint()..color = color);
    }
  }

  static void _star(Canvas canvas, Offset c, double r, double turn, Paint paint) {
    final path = Path();
    for (var k = 0; k < 10; k++) {
      final a = turn + k * math.pi / 5 - math.pi / 2;
      final d = k.isEven ? r : r * 0.45;
      final p = c + Offset(math.cos(a), math.sin(a)) * d;
      if (k == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    canvas.drawPath(path..close(), paint);
  }

  @override
  bool shouldRepaint(covariant _StarsPainter old) => false;
}

/// Un léger balancement de [child] quand [active] devient vrai (réponse à revoir) :
/// doux, jamais punitif.
class Wiggle extends StatefulWidget {
  const Wiggle({super.key, required this.active, required this.child});

  final bool active;
  final Widget child;

  @override
  State<Wiggle> createState() => _WiggleState();
}

class _WiggleState extends State<Wiggle> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 550));

  @override
  void didUpdateWidget(Wiggle old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active && !MediaQuery.of(context).disableAnimations) {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final v = _c.value;
        final dx = v == 0 || v == 1 ? 0.0 : math.sin(v * math.pi * 4) * 6 * (1 - v);
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: widget.child,
    );
  }
}

/// La petite fête de fin de leçon : une feuille pousse, avec quelques étoiles.
/// Elle dure moins de 2 secondes et se ferme d'un toucher.
Future<void> showLessonDone(BuildContext context,
    {required Color color, required bool newLeaf}) async {
  if (MediaQuery.of(context).disableAnimations) return;
  await showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Fermer',
    barrierColor: const Color(0x33000000),
    transitionDuration: const Duration(milliseconds: 200),
    pageBuilder: (context, _, __) => _LessonDone(color: color, newLeaf: newLeaf),
    transitionBuilder: (context, a, _, child) => FadeTransition(opacity: a, child: child),
  );
}

class _LessonDone extends StatefulWidget {
  const _LessonDone({required this.color, required this.newLeaf});

  final Color color;
  final bool newLeaf;

  @override
  State<_LessonDone> createState() => _LessonDoneState();
}

class _LessonDoneState extends State<_LessonDone> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1300))..forward();
  Timer? _close;

  @override
  void initState() {
    super.initState();
    _close = Timer(const Duration(milliseconds: 1900), () {
      if (mounted && ModalRoute.of(context)?.isCurrent == true) Navigator.of(context).pop();
    });
  }

  @override
  void dispose() {
    _close?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Semantics(
        liveRegion: true,
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 22, 28, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 120,
                  height: 110,
                  child: CustomPaint(painter: _LeafPainter(_c, widget.color)),
                ),
                const SizedBox(height: 8),
                Text(widget.newLeaf ? 'Une feuille pousse\nsur ton arbre !' : 'Bravo, leçon revue !',
                    textAlign: TextAlign.center, style: titleStyle(21, color: AppColors.green)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LeafPainter extends CustomPainter {
  _LeafPainter(this.t, this.color) : super(repaint: t);

  final Animation<double> t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final v = t.value;
    final c = Offset(size.width / 2, size.height * 0.62);
    // La tige qui monte, puis la feuille qui s'ouvre.
    final stem = Curves.easeOut.transform(const Interval(0, 0.35).transform(v));
    canvas.drawLine(
      Offset(c.dx, size.height),
      Offset(c.dx, size.height - (size.height - c.dy) * stem),
      Paint()
        ..color = const Color(0xFF8B6B47)
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
    final open = Curves.elasticOut.transform(const Interval(0.25, 1).transform(v));
    if (open > 0) {
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(-0.5);
      canvas.scale(open);
      final leaf = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(30, -22, 0, -62)
        ..quadraticBezierTo(-30, -22, 0, 0);
      canvas.drawPath(leaf, Paint()..color = color);
      canvas.drawLine(const Offset(0, 0), const Offset(0, -55),
          Paint()
            ..color = Colors.white.withValues(alpha: 0.6)
            ..strokeWidth = 2);
      canvas.restore();
    }
    // Quelques étoiles autour.
    final sparkle = const Interval(0.4, 1).transform(v);
    if (sparkle > 0 && sparkle < 1) {
      for (var i = 0; i < 6; i++) {
        final a = i * math.pi / 3 + 0.4;
        final o = Offset(size.width / 2, size.height * 0.4) +
            Offset(math.cos(a), math.sin(a)) * (30 + 26 * sparkle);
        _StarsPainter._star(canvas, o, 5, sparkle * 3 + i,
            Paint()..color = AppColors.sun.withValues(alpha: 1 - sparkle));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LeafPainter old) => old.color != color;
}
