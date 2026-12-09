part of '../journey_map.dart';

// Le jardin sous le chemin : des collines (plus pâles au loin, en haut), des arbres
// sur les côtés, des fleurs qui ont poussé près des étapes faites.
// Ses couleurs suivent le moment de la journée (models : sky.dart).

class _Teintes {
  const _Teintes(this.loin, this.pres, this.feuille, this.feuille2, this.tronc, this.ombre);

  final Color loin;
  final Color pres;
  final Color feuille;
  final Color feuille2;
  final Color tronc;
  final Color ombre;

  static _Teintes de(SkyPhase phase) => switch (phase) {
        SkyPhase.aube => const _Teintes(Color(0xFFE6F0D2), Color(0xFFA8D48C), Color(0xFF6DB55E), Color(0xFF4FA34A),
            Color(0xFF7A5230), Color(0x1A000000)),
        SkyPhase.jour => const _Teintes(Color(0xFFDDEFC8), Color(0xFF8ECB6E), Color(0xFF5BB356), Color(0xFF3E9140),
            Color(0xFF7A5230), Color(0x1F000000)),
        SkyPhase.soir => const _Teintes(Color(0xFFF0E2B8), Color(0xFFA9B95E), Color(0xFF6E9E48), Color(0xFF4F7F36),
            Color(0xFF6B4423), Color(0x26000000)),
        SkyPhase.nuit => const _Teintes(Color(0xFF2B4A49), Color(0xFF1F3B35), Color(0xFF2F5F45), Color(0xFF244D38),
            Color(0xFF3E2C1C), Color(0x33000000)),
      };
}

class _JardinPainter extends CustomPainter {
  _JardinPainter({required this.centers, required this.states, required this.phase});

  final List<Offset> centers;
  final List<StopState> states;
  final SkyPhase phase;

  @override
  void paint(Canvas canvas, Size size) {
    final t = _Teintes.de(phase);
    final w = size.width;

    // Les collines : une bande toutes les 300 px, plus riche en bas (près), plus pâle en haut (loin).
    for (var y = 120.0, i = 0; y < size.height + 300; y += 300, i++) {
      final k = (y / size.height).clamp(0.0, 1.0);
      final color = Color.lerp(t.loin, t.pres, k)!.withValues(alpha: phase == SkyPhase.nuit ? 0.9 : 0.75);
      final d = i.isEven ? 1.0 : -1.0;
      final hill = Path()
        ..moveTo(-10, y + 30 * d)
        ..quadraticBezierTo(w * 0.25, y - 40 * d, w * 0.5, y)
        ..quadraticBezierTo(w * 0.75, y + 40 * d, w + 10, y - 20 * d)
        ..lineTo(w + 10, y + 230)
        ..lineTo(-10, y + 230)
        ..close();
      // La colline se fond vers le bas : on voit le ciel et le sol entre deux collines.
      canvas.drawPath(
          hill,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [color, color.withValues(alpha: 0)],
            ).createShader(Rect.fromLTWH(0, y - 40, w, 270)));
    }

    // Les arbres : un sur deux étapes, du côté libre ; plus grands près, plus petits loin.
    for (var i = 0; i < centers.length; i++) {
      if (i % 2 == 1 || states[i] == StopState.current) continue;
      final c = centers[i];
      // Entre deux étapes (là où il n'y a pas d'étiquette), une fois à gauche, une fois à droite.
      final x = (i ~/ 2).isEven ? 34.0 : w - 34;
      final k = 0.65 + 0.5 * (c.dy / size.height).clamp(0.0, 1.0);
      _arbre(canvas, Offset(x, c.dy + 72), k, t);
    }

    // Les fleurs : elles ont poussé près des étapes faites.
    const couleurs = [Color(0xFFF28FA8), Color(0xFFFFD25A), Colors.white];
    for (var i = 0; i < centers.length; i++) {
      if (states[i] != StopState.done) continue;
      final c = centers[i];
      final cote = c.dx <= w / 2 ? -1.0 : 1.0;
      for (var f = 0; f < 3; f++) {
        final o = c + Offset(cote * (44.0 + f * 9), 26.0 + (f.isOdd ? -10 : 0));
        _fleur(canvas, o, couleurs[(i + f) % 3], phase == SkyPhase.nuit);
      }
    }
  }

  static void _arbre(Canvas canvas, Offset pied, double k, _Teintes t) {
    // Ombre vers la gauche (le soleil est à droite).
    canvas.drawOval(Rect.fromCenter(center: pied + Offset(-10 * k, 0), width: 46 * k, height: 10 * k),
        Paint()..color = t.ombre);
    canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(pied.dx - 4 * k, pied.dy - 34 * k, 8 * k, 34 * k), Radius.circular(2 * k)),
        Paint()..color = t.tronc);
    canvas.drawCircle(pied + Offset(0, -46 * k), 22 * k, Paint()..color = t.feuille);
    canvas.drawCircle(pied + Offset(14 * k, -36 * k), 13 * k, Paint()..color = t.feuille2);
    canvas.drawCircle(pied + Offset(-8 * k, -54 * k), 8 * k, Paint()..color = Colors.white.withValues(alpha: 0.12));
  }

  static void _fleur(Canvas canvas, Offset o, Color c, bool nuit) {
    final p = Paint()..color = nuit ? c.withValues(alpha: 0.6) : c;
    for (var k = 0; k < 5; k++) {
      final a = k * 2 * math.pi / 5;
      canvas.drawCircle(o + Offset(math.cos(a), math.sin(a)) * 3.4, 2.6, p);
    }
    canvas.drawCircle(o, 2, Paint()..color = AppColors.sun);
  }

  @override
  bool shouldRepaint(covariant _JardinPainter old) =>
      old.phase != phase || !listEquals(old.centers, centers) || !listEquals(old.states, states);
}
