part of 'pause_question.dart';

// Le dessin de la pause-question : couleurs, boutons, ornements (voir pause_question.dart).

/// Les couleurs de l'univers de la Hijra (docs/conception/pilote-video/hijra.md).
class _C {
  static const creme = Color(0xFFFFF6E8);
  static const mielClair = Color(0xFFFFD68C);
  static const ombre = Color(0xFF1E0E04);
  static const brun = Color(0xFF341A0C);
  static const encre = Color(0xFF4A260E);
  static const lecture = Color(0xFF8A5428);
  static const verre = Color(0xFFFFF1D8);
  static const levre = Color(0xFF965C30);
  static const levreMiel = Color(0xFFC47828);
  static const lisere = Color(0xFFD6964A);
  static const miel1 = Color(0xFFFFE2A0);
  static const miel2 = Color(0xFFF4B054);
  static const indigo = Color(0xFF1F4E8C);
  static const soleil = Color(0xFFF5A524);
}

/// lu : la voix lit cette réponse (elle s'agrandit et s'entoure de miel) ; retrait : une autre est lue.
enum _Etat { libre, lu, retrait, juste, faux, efface }

/// Une réponse : un gros bouton de « verre de sable », avec une épaisseur dessous
/// (on a envie d'appuyer) et un fin liseré doré, comme une enluminure.
class _Bouton extends StatelessWidget {
  const _Bouton({
    required this.k,
    required this.choix,
    required this.etat,
    required this.pulse,
    required this.index,
    required this.total,
    required this.onTap,
  });

  final double k;
  final PauseChoice choix;
  final _Etat etat;
  final Animation<double> pulse;
  final int index;
  final int total;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final juste = etat == _Etat.juste;
    final faux = etat == _Etat.faux;
    final efface = etat == _Etat.efface;
    final lu = etat == _Etat.lu;
    final retrait = etat == _Etat.retrait;
    final levre = 12 * k + 2;
    final rayon = BorderRadius.circular(200);
    final enfonce = faux ? 6 * k + 2 : 0.0;
    final lecture = choix.lecture;
    final libelle = lecture == null ? choix.text : '${choix.text}, $lecture';
    return Semantics(
      button: true,
      label: 'Réponse ${index + 1} sur $total : $libelle',
      child: AnimatedOpacity(
        opacity: efface ? 0.12 : (faux ? 0.45 : (retrait ? 0.5 : 1)),
        duration: const Duration(milliseconds: 300),
        child: AnimatedScale(
        scale: lu ? 1.08 : 1,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutBack,
        child: AnimatedBuilder(
          animation: pulse,
          builder: (_, child) => Transform.scale(scale: 1 + 0.06 * math.sin(math.pi * pulse.value), child: child),
          child: GestureDetector(
            onTap: onTap,
            child: Stack(
              children: [
                // L'épaisseur, dessous.
                Positioned.fill(
                  top: levre,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: juste ? _C.levreMiel : _C.levre,
                      borderRadius: rayon,
                      boxShadow: [BoxShadow(color: _C.ombre.withValues(alpha: 0.45), blurRadius: 16 * k, offset: Offset(0, 8 * k))],
                    ),
                  ),
                ),
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 160),
                  left: 0,
                  right: 0,
                  top: enfonce,
                  bottom: levre - enfonce,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: rayon,
                      boxShadow: juste || lu
                          ? [
                              BoxShadow(
                                  color: const Color(0xFFFFC86E).withValues(alpha: lu ? 0.9 : 0.75),
                                  blurRadius: 40 * k + 8,
                                  spreadRadius: lu ? 4 * k + 1 : 0)
                            ]
                          : null,
                    ),
                    child: ClipRRect(
                      borderRadius: rayon,
                      child: BackdropFilter(
                        filter: ui.ImageFilter.blur(sigmaX: 14 * k + 2, sigmaY: 14 * k + 2),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 350),
                          decoration: BoxDecoration(
                            borderRadius: rayon,
                            color: juste ? null : (lu ? const Color(0xFFFFFBF2) : _C.verre.withValues(alpha: 0.72)),
                            gradient: juste
                                ? const LinearGradient(
                                    begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [_C.miel1, _C.miel2])
                                : null,
                            border: Border.all(
                                color: lu ? _C.soleil : const Color(0xFFFFFAF0), width: lu ? 7 * k + 2 : 3 * k + 0.5),
                          ),
                          padding: EdgeInsets.all(9 * k + 1),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: rayon,
                              border: Border.all(
                                  color: (juste ? const Color(0xFFFFF6DC) : _C.lisere).withValues(alpha: 0.75),
                                  width: 2 * k + 0.4),
                            ),
                            child: Center(child: _texte()),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        ),
      ),
    );
  }

  Widget _texte() {
    final lecture = choix.lecture;
    final principal = choix.arabe
        ? Text(choix.text,
            textDirection: TextDirection.rtl,
            style: GoogleFonts.getFont('Amiri',
                fontSize: math.max(92 * k, 24), fontWeight: FontWeight.w700, color: _C.encre, height: 1.25))
        : Text(choix.text,
            textAlign: TextAlign.center,
            style: GoogleFonts.getFont('Baloo Bhaijaan 2',
                fontSize: math.max(66 * k, 17), fontWeight: FontWeight.w800, color: _C.encre, height: 1.1));
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          principal,
          if (lecture != null)
            Text(lecture,
                style: GoogleFonts.getFont('Baloo Bhaijaan 2',
                    fontSize: math.max(34 * k, 11), fontWeight: FontWeight.w700, color: _C.lecture, height: 1.0)),
        ],
      ),
    );
  }
}

/// Le filet d'ornement : deux traits qui s'effacent vers l'extérieur, une étoile à huit branches au milieu.
class _Filet extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.height * 0.42;
    for (final s in [-1.0, 1.0]) {
      final debut = c + Offset(s * r * 2, 0);
      final fin = Offset(s < 0 ? 0 : size.width, c.dy);
      final p = Paint()
        ..strokeWidth = math.max(1, size.height / 9)
        ..shader = ui.Gradient.linear(debut, fin, [_C.mielClair.withValues(alpha: 0.8), _C.mielClair.withValues(alpha: 0)]);
      canvas.drawLine(debut, fin, p);
    }
    _etoile(canvas, c, r, _C.mielClair.withValues(alpha: 0.9), math.max(1, size.height / 10));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Étoile à huit branches (deux carrés croisés), contour seulement, avec un point au centre.
void _etoile(Canvas canvas, Offset c, double r, Color color, double trait) {
  final p = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = trait
    ..color = color;
  for (final rot in [0.0, math.pi / 4]) {
    final path = Path();
    for (var i = 0; i < 4; i++) {
      final a = rot + math.pi / 4 + i * math.pi / 2;
      final pt = c + Offset(r * math.cos(a), r * math.sin(a));
      i == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
    }
    path.close();
    canvas.drawPath(path, p);
  }
  canvas.drawCircle(c, r * 0.22, Paint()..color = color);
}

/// Quelques grains dorés et petites étoiles qui montent au-dessus de la bonne réponse.
class _Grains extends CustomPainter {
  _Grains({required this.t, required this.cote});

  final double t;

  /// -1 : bouton de gauche, 1 : bouton de droite.
  final int cote;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final rnd = math.Random(7);
    final x0 = cote < 0 ? 0.0 : (cote > 0 ? size.width / 2 : size.width / 4);
    final w = size.width / 2;
    final fondu = t < 0.7 ? 1.0 : (1 - t) / 0.3;
    for (var i = 0; i < 28; i++) {
      final x = x0 + w * (0.08 + 0.84 * rnd.nextDouble());
      final vitesse = 0.5 + rnd.nextDouble();
      final y = size.height * (1 - t * vitesse * 0.9) - rnd.nextDouble() * 20;
      final r = (2.5 + rnd.nextDouble() * 3.5) * size.height / 200;
      final a = (0.45 + 0.45 * rnd.nextDouble()) * fondu;
      if (i % 9 == 0) {
        _etoile(canvas, Offset(x, y), r * 2.4, const Color(0xFFFFE8AA).withValues(alpha: a * 0.8), math.max(1, r / 3));
      } else {
        canvas.drawCircle(Offset(x, y), r, Paint()..color = const Color(0xFFFFE6A5).withValues(alpha: a));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _Grains old) => old.t != t;
}

/// L'anneau qui se remplit autour de ▶ : la vidéo va reprendre d'elle-même.
class _Anneau extends CustomPainter {
  _Anneau(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    canvas.drawCircle(c, r, Paint()..color = _C.creme.withValues(alpha: 0.94));
    final trait = r * 0.16;
    canvas.drawArc(Rect.fromCircle(center: c, radius: r - trait), -math.pi / 2, 2 * math.pi * t, false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = trait
          ..strokeCap = StrokeCap.round
          ..color = _C.soleil);
    final u = r * 0.36;
    final play = Path()
      ..moveTo(c.dx - u * 0.55, c.dy - u)
      ..lineTo(c.dx - u * 0.55, c.dy + u)
      ..lineTo(c.dx + u * 0.95, c.dy)
      ..close();
    canvas.drawPath(play, Paint()..color = _C.indigo);
  }

  @override
  bool shouldRepaint(covariant _Anneau old) => old.t != t;
}
