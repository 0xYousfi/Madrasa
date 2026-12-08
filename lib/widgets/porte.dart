import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/universes.dart';
import '../theme.dart';

/// Le petit passage à l'ouverture d'une leçon : une porte aux couleurs de l'univers, avec son
/// signe au-dessus ; elle s'ouvre sur une lumière, et l'on entre dans la leçon.
/// Environ 1,6 seconde ; un toucher la fait passer. Rien si l'appareil demande moins d'animations.
class PorteUnivers extends StatefulWidget {
  const PorteUnivers({super.key, required this.universe, required this.title, required this.onDone});

  final Universe universe;
  final String title;
  final VoidCallback onDone;

  @override
  State<PorteUnivers> createState() => _PorteUniversState();
}

class _PorteUniversState extends State<PorteUnivers> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1700));
  bool _fini = false;

  @override
  void initState() {
    super.initState();
    _c.addStatusListener((s) {
      if (s == AnimationStatus.completed) _finir();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.of(context).disableAnimations) {
        _finir();
      } else {
        _c.forward();
      }
    });
  }

  void _finir() {
    if (_fini) return;
    _fini = true;
    widget.onDone();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final u = widget.universe;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _finir,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = _c.value;
          // 0 → 0,25 : la porte apparaît ; 0,3 → 0,75 : elle s'ouvre ; 0,75 → 1 : on entre (fondu).
          final appear = Curves.easeOutBack.transform((t / 0.25).clamp(0.0, 1.0));
          final open = Curves.easeInOut.transform(((t - 0.3) / 0.45).clamp(0.0, 1.0));
          final enter = Curves.easeIn.transform(((t - 0.75) / 0.25).clamp(0.0, 1.0));
          return Opacity(
            opacity: 1 - enter,
            child: ColoredBox(
              color: u.bg,
              child: Center(
                child: Transform.scale(
                  scale: (0.6 + 0.4 * appear) * (1 + 1.6 * enter),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(u.icon, color: u.fg, size: 44),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: 170,
                        height: 230,
                        child: CustomPaint(painter: _PortePainter(u.fg, open)),
                      ),
                      const SizedBox(height: 14),
                      Text(u.label, style: bodyStyle(14, weight: FontWeight.w800, color: u.fg)),
                      const SizedBox(height: 2),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 300),
                        child: Text(widget.title, textAlign: TextAlign.center, style: titleStyle(22)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PortePainter extends CustomPainter {
  _PortePainter(this.color, this.open);

  final Color color;
  final double open;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    // L'arche : un rectangle surmonté d'un demi-cercle.
    final arche = Path()
      ..moveTo(0, h)
      ..lineTo(0, w / 2)
      ..arcToPoint(Offset(w, w / 2), radius: Radius.circular(w / 2))
      ..lineTo(w, h)
      ..close();
    // Derrière la porte : la lumière.
    canvas.drawPath(arche, Paint()..color = const Color(0xFFFFF4D0));
    canvas.save();
    canvas.clipPath(arche);
    final glow = Paint()
      ..shader = RadialGradient(colors: [Colors.white, const Color(0x00FFF4D0)])
          .createShader(Rect.fromCircle(center: Offset(w / 2, h * 0.55), radius: h * 0.6 * (0.3 + open)));
    canvas.drawRect(Offset.zero & size, glow);
    // Les deux battants, qui tournent vers l'extérieur (vus de face : ils rétrécissent).
    final battant = Paint()..color = color;
    final bord = Paint()
      ..color = Color.lerp(color, Colors.black, 0.25)!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    final k = math.cos(open * math.pi / 2).clamp(0.0, 1.0);
    for (final gauche in [true, false]) {
      final larg = w / 2 * k;
      final r = gauche ? Rect.fromLTWH(0, 0, larg, h) : Rect.fromLTWH(w - larg, 0, larg, h);
      canvas.drawRect(r, battant);
      canvas.drawRect(r, bord);
      if (k > 0.2) {
        final poignee = Offset(gauche ? r.right - 10 : r.left + 10, h * 0.6);
        canvas.drawCircle(poignee, 5, Paint()..color = const Color(0xFFF4C542));
      }
    }
    canvas.restore();
    canvas.drawPath(
        arche,
        Paint()
          ..color = Color.lerp(color, Colors.black, 0.35)!
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6);
  }

  @override
  bool shouldRepaint(covariant _PortePainter old) => old.open != open || old.color != color;
}
