part of '../lanterne_game_screen.dart';

// Le dessin : un ciel doux (la nuit pour la lanterne), l'ombre de la figure, les pièces en relief
// (dégradé, bord clair en haut, ombre portée quand on les tient), et la figure qui s'illumine à la fin.

/// Les couleurs des pièces de chaque figure : chaudes et bien distinctes, lisibles de loin (projection).
const couleursLanterne = <String, List<Color>>{
  'maison': [Color(0xFFD9822B), Color(0xFFE8C27A), Color(0xFF8C5A3C)],
  'bateau': [Color(0xFFF4EBD9), Color(0xFF9C6B3F), Color(0xFF7A4E2A), Color(0xFF7A4E2A)],
  'lanterne': [Color(0xFFC9A227), Color(0xFF1F6F6B), Color(0xFFE0A93B), Color(0xFFD4952C), Color(0xFF1F6F6B), Color(0xFFC9A227)],
  'palmier': [Color(0xFF3FA36B), Color(0xFF2E8B57), Color(0xFF4FB477), Color(0xFF2E8B57), Color(0xFF3FA36B), Color(0xFF8C5A3C), Color(0xFFE8C27A)],
  'chameau': [Color(0xFFC8955A), Color(0xFFB9824A), Color(0xFFC8955A), Color(0xFFD4A36A), Color(0xFFA8743F), Color(0xFFA8743F), Color(0xFFB9824A)],
};

class _LanternePainter extends CustomPainter {
  _LanternePainter({
    required this.figure,
    required this.trous,
    required this.pleins,
    required this.pieces,
    required this.prise,
    required this.contours,
    required this.echelle,
    required this.origine,
    required this.t,
    required this.finT,
  });

  final String figure;
  final List<List<Offset>> trous;
  final List<bool> pleins;
  final List<_Piece> pieces;
  final _Piece? prise;
  final bool contours;
  final double echelle;
  final Offset origine;
  final double t;
  final double finT;

  Offset _e(Offset u) => origine + u * echelle;
  Path _chemin(List<Offset> poly) => Path()..addPolygon([for (final p in poly) _e(p)], true);

  bool get _nuit => figure.startsWith('lanterne');

  @override
  void paint(Canvas canvas, Size size) {
    final fond = Offset.zero & size;
    canvas.drawRRect(
        RRect.fromRectAndRadius(fond, const Radius.circular(24)),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: _nuit
                ? const [Color(0xFF1E2A4A), Color(0xFF3B4A7A)]
                : const [Color(0xFFBFE3F2), Color(0xFFF7E9C8)],
          ).createShader(fond));
    if (_nuit) _etoiles(canvas, size);

    // L'ombre de la figure : là où vont les pièces.
    final ombre = Paint()..color = _nuit ? const Color(0x66000000) : const Color(0x40203040);
    for (var i = 0; i < trous.length; i++) {
      canvas.drawPath(_chemin(trous[i]), ombre);
    }
    if (contours) {
      final trait = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.white.withValues(alpha: 0.55);
      for (var i = 0; i < trous.length; i++) {
        if (!pleins[i]) canvas.drawPath(_chemin(trous[i]), trait);
      }
    }

    // La figure finie s'illumine (la lanterne s'allume).
    if (finT >= 0) _lumiere(canvas);

    for (final p in pieces) {
      _piece(canvas, p);
    }
  }

  void _etoiles(Canvas canvas, Size size) {
    final rnd = math.Random(7);
    for (var i = 0; i < 40; i++) {
      final a = 0.35 + 0.35 * math.sin(t * 1.3 + i);
      canvas.drawCircle(Offset(rnd.nextDouble() * size.width, rnd.nextDouble() * size.height * 0.6),
          rnd.nextDouble() * 1.6 + 0.6, Paint()..color = Colors.white.withValues(alpha: a));
    }
  }

  void _lumiere(Canvas canvas) {
    final k = ((t - finT) / 0.8).clamp(0.0, 1.0);
    final toutes = trous.expand((p) => p);
    final cadre = cadreDe(toutes);
    final c = _e(_nuit ? Offset(cadre.center.dx, cadre.top + cadre.height * 0.55) : cadre.center);
    final r = cadre.longestSide * echelle * (_nuit ? 0.75 : 0.65);
    final battement = 0.85 + 0.15 * math.sin((t - finT) * 5);
    canvas.drawCircle(
        c,
        r,
        Paint()
          ..shader = RadialGradient(colors: [
            const Color(0xFFFFE08A).withValues(alpha: 0.75 * k * battement),
            const Color(0x00FFE08A),
          ]).createShader(Rect.fromCircle(center: c, radius: r)));
    // Des étincelles dorées qui montent.
    final rnd = math.Random(3);
    for (var i = 0; i < 18; i++) {
      final vie = ((t - finT) * 0.6 + rnd.nextDouble()) % 1;
      final x = c.dx + (rnd.nextDouble() - 0.5) * r * 1.4;
      final y = c.dy + r * 0.5 - vie * r * 1.3;
      canvas.drawCircle(Offset(x, y), 2.4, Paint()..color = const Color(0xFFFFD36B).withValues(alpha: k * (1 - vie)));
    }
  }

  void _piece(Canvas canvas, _Piece p) {
    var poly = p.polygone;
    final dt = t - p.secoue;
    if (dt < 0.45) {
      // Faux dépôt : la pièce secoue doucement la tête.
      final dx = math.sin(dt * 40) * (0.45 - dt) * 0.25;
      poly = [for (final o in poly) o + Offset(dx, 0)];
    }
    final tenue = identical(p, prise);
    final chemin = _chemin(poly);
    if (!p.pose) {
      canvas.drawPath(chemin.shift(Offset(0, tenue ? 8 : 4)), Paint()..color = const Color(0x33000000));
    }
    final b = chemin.getBounds();
    final clair = Color.lerp(p.couleur, Colors.white, tenue ? 0.35 : 0.22)!;
    final sombre = Color.lerp(p.couleur, Colors.black, 0.18)!;
    canvas.drawPath(
        chemin,
        Paint()
          ..shader = LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [clair, p.couleur, sombre])
              .createShader(b));
    canvas.drawPath(
        chemin,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round
          ..color = Color.lerp(p.couleur, Colors.black, 0.35)!);
    // Un liseré clair sur les bords du haut : le relief.
    final lumiere = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: 0.45);
    final e = [for (final o in poly) _e(o)];
    for (var i = 0; i < e.length; i++) {
      final a = e[i], c = e[(i + 1) % e.length];
      if ((c - a).dx > 0 && (c - a).dy <= (c - a).dx.abs() * 0.6) {
        canvas.drawLine(Offset.lerp(a, c, 0.08)!, Offset.lerp(a, c, 0.92)!, lumiere);
      }
    }
    // Après un faux dépôt dans le mauvais sens : une petite flèche « tourne-moi ».
    if (p.aTourner && !p.pose && dt < 2.5) {
      final c = b.center;
      final r = math.min(b.shortestSide * 0.28, 16.0);
      final fl = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = Colors.white;
      canvas.drawArc(Rect.fromCircle(center: c, radius: r), -math.pi * 0.9, math.pi * 1.5, false, fl);
      final bout = c + Offset(math.cos(math.pi * 0.6), math.sin(math.pi * 0.6)) * r;
      canvas.drawLine(bout, bout + const Offset(-6, -2), fl);
      canvas.drawLine(bout, bout + const Offset(1, -7), fl);
    }
  }

  @override
  bool shouldRepaint(covariant _LanternePainter old) => true;
}
