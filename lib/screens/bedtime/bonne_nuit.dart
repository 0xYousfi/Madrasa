part of '../bedtime_screen.dart';

// La bonne nuit et le décor du camp sous les étoiles.

/// « Bonne nuit » : un écran presque noir, puis retour à l'appli.
class _GoodNight extends StatefulWidget {
  const _GoodNight({required this.onClose});

  final VoidCallback onClose;

  @override
  State<_GoodNight> createState() => _GoodNightState();
}

class _GoodNightState extends State<_GoodNight> {
  @override
  void initState() {
    super.initState();
    // Une veillée finie par l'invocation du coucher (trésor « Le sommeil en paix »).
    tresors.noter('coucher', parJour: true);
    Future.delayed(const Duration(seconds: 12), () {
      if (mounted) widget.onClose();
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onClose,
      child: Scaffold(
        backgroundColor: const Color(0xFF05070F),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.nightlight_round, color: _gold, size: 64),
              const SizedBox(height: 16),
              Text(appState.childName.isEmpty ? 'Bonne nuit !' : 'Bonne nuit, ${appState.childName} !', style: titleStyle(26, color: _gold)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Le décor de la veillée : un ciel étoilé, une lune, une tente et sa lanterne.
class _NightCamp extends CustomPainter {
  const _NightCamp();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final rnd = Random(3);
    for (var i = 0; i < 40; i++) {
      canvas.drawCircle(Offset(rnd.nextDouble() * w, rnd.nextDouble() * h * 0.7), rnd.nextDouble() * 1.6 + 0.6,
          Paint()..color = Colors.white.withValues(alpha: 0.5 + rnd.nextDouble() * 0.5));
    }
    // La lune.
    canvas.drawCircle(Offset(w * 0.82, h * 0.25), 18, Paint()..color = _gold);
    canvas.drawCircle(Offset(w * 0.82 + 8, h * 0.25 - 4), 16, Paint()..color = _night);
    // Le sol et la tente.
    canvas.drawRect(Rect.fromLTWH(0, h * 0.86, w, h * 0.14), Paint()..color = const Color(0xFF1C2A4D));
    final cx = w * 0.42, base = h * 0.88;
    canvas.drawPath(
        Path()
          ..moveTo(cx - 70, base)
          ..lineTo(cx, base - 70)
          ..lineTo(cx + 70, base)
          ..close(),
        Paint()..color = const Color(0xFF3A4C7E));
    canvas.drawPath(
        Path()
          ..moveTo(cx - 14, base)
          ..lineTo(cx, base - 30)
          ..lineTo(cx + 14, base)
          ..close(),
        Paint()..color = const Color(0xFF0F1730));
    // La lanterne et sa lumière.
    final lx = cx + 100, ly = base - 22;
    canvas.drawCircle(
        Offset(lx, ly),
        40,
        Paint()
          ..shader = RadialGradient(colors: [_gold.withValues(alpha: 0.45), _gold.withValues(alpha: 0)])
              .createShader(Rect.fromCircle(center: Offset(lx, ly), radius: 40)));
    canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(lx, ly), width: 16, height: 22), const Radius.circular(4)),
        Paint()..color = _gold);
    canvas.drawLine(Offset(lx, ly - 11), Offset(lx, base - 50),
        Paint()
          ..color = const Color(0xFF8B6B47)
          ..strokeWidth = 2);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
