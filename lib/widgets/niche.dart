import 'package:flutter/material.dart';

import '../theme.dart';
import 'tresors_ui.dart' show arabeTresor;

/// La salle aux trésors (maquettes 5 et 6) : des niches en arc andalou, comme l'arc des
/// chapitres sur le chemin. Pierre claire, frise verte, intérieur doré quand le trésor
/// est trouvé ; gris-vert avec une ombre et un « ? » quand il reste à trouver.

const pierreClaire = Color(0xFFF7F0E2);
const vertProfond = Color(0xFF1E4E45);
const brunTresor = Color(0xFF8A4B00);

class NicheTresor extends StatelessWidget {
  const NicheTresor({
    super.key,
    required this.icone,
    required this.trouve,
    this.largeur = 104,
    this.hauteur = 128,
    this.favori = false,
    this.lumiere = 1,
    this.child,
  });

  final IconData icone;
  final bool trouve;
  final double largeur;
  final double hauteur;
  final bool favori;

  /// La lumière dorée à l'intérieur (0 à 1), pour l'annonce.
  final double lumiere;

  /// À la place de l'icône (le trésor qui monte, dans l'annonce).
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final r = largeur / 2;
    final bord = largeur * 0.075;
    return SizedBox(
      width: largeur,
      height: hauteur,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // La pierre de l'arc.
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.vertical(top: Radius.circular(r), bottom: const Radius.circular(10)),
              gradient: const LinearGradient(colors: [Color(0xFFE9DFCB), pierreClaire, Color(0xFFDCCFB5)]),
              border: Border.all(color: const Color(0xFFBFAE8C), width: 1.5),
              boxShadow: const [BoxShadow(color: Color(0xFFCDBB97), offset: Offset(0, 3))],
            ),
          ),
          // La frise, en pointillés verts sur le haut de l'arc.
          Positioned(
            left: 4,
            right: 4,
            top: 3,
            height: hauteur * 0.42,
            child: CustomPaint(painter: _FrisePainter(rayon: r - 4)),
          ),
          // Le creux, doré ou gris-vert.
          Positioned(
            left: bord,
            right: bord,
            top: bord,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.vertical(top: Radius.circular(r - bord), bottom: const Radius.circular(4)),
                gradient: RadialGradient(
                  center: const Alignment(0, 0.25),
                  radius: 0.85,
                  colors: trouve
                      ? [
                          Color.lerp(const Color(0xFFE9DFCB), const Color(0xFFFFF6D6), lumiere)!,
                          Color.lerp(const Color(0xFFE2D6BE), const Color(0xFFFFE08A), lumiere)!,
                          Color.lerp(const Color(0xFFD6C8AC), const Color(0xFFF2B544), lumiere)!,
                        ]
                      : const [Color(0xFFDCE8E4), Color(0xFFCCDDD7), Color(0xFFC3D5CF)],
                ),
                boxShadow: const [BoxShadow(color: Color(0x40784600), blurRadius: 8, offset: Offset(0, 4), spreadRadius: -6)],
              ),
              alignment: const Alignment(0, 0.1),
              child: child ??
                  Icon(icone,
                      size: largeur * 0.5,
                      color: trouve ? brunTresor : const Color(0xFF9FB3AC).withValues(alpha: 0.6)),
            ),
          ),
          if (!trouve)
            Positioned(
              top: hauteur * 0.1,
              right: largeur * 0.18,
              child: Text('?', style: titleStyle(largeur * 0.17, color: const Color(0xFF6F8A82))),
            ),
          if (favori)
            const Positioned(
              top: -8,
              right: -8,
              child: Icon(Icons.star_rounded, size: 26, color: Color(0xFFFFD25A),
                  shadows: [Shadow(color: Color(0xFFB07A10), blurRadius: 1, offset: Offset(0, 1))]),
            ),
        ],
      ),
    );
  }
}

class _FrisePainter extends CustomPainter {
  _FrisePainter({required this.rayon});

  final double rayon;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final path = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, rayon)
      ..arcToPoint(Offset(w, rayon), radius: Radius.circular(w / 2))
      ..lineTo(w, size.height);
    final p = Paint()
      ..color = const Color(0xCC3E8E7E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 9) {
        canvas.drawPath(m.extractPath(d, d + 4.5), p);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _FrisePainter old) => old.rayon != rayon;
}

/// La plaque dorée sous une niche, avec le nom arabe du trésor (ses voyelles tiennent dedans).
class PlaqueDoree extends StatelessWidget {
  const PlaqueDoree({super.key, required this.texte, this.largeur = 96, this.taille = 17, this.vide = false});

  final String texte;
  final double largeur;
  final double taille;
  final bool vide;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: largeur,
      padding: const EdgeInsets.fromLTRB(6, 3, 6, 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        gradient: vide ? null : const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [Color(0xFFFFE7A0), Color(0xFFF2B544)]),
        color: vide ? const Color(0xFFE5ECE9) : null,
        border: Border.all(color: vide ? const Color(0xFFB9CAC4) : const Color(0xFFB07A10), width: 1.5),
        boxShadow: [BoxShadow(color: vide ? const Color(0xFFA9BBB5) : const Color(0xFF8A5A10), offset: const Offset(0, 2))],
      ),
      child: vide
          ? Text('· · ·', textAlign: TextAlign.center, style: bodyStyle(14, weight: FontWeight.w800, color: const Color(0xFF9FB3AC), height: 1.9))
          : FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(texte,
                  maxLines: 1,
                  textDirection: TextDirection.rtl,
                  style: arabeTresor(taille, color: const Color(0xFF5A3A00)).copyWith(height: 1.75)),
            ),
    );
  }
}

/// Le motif d'étoiles géométriques, très léger, derrière la salle aux trésors.
class ZelligePainter extends CustomPainter {
  const ZelligePainter({this.couleur = const Color(0xFFE7C98A), this.opacite = 0.55});

  final Color couleur;
  final double opacite;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = couleur.withValues(alpha: opacite)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    const pas = 36.0;
    for (var y = 0.0; y < size.height + pas; y += pas) {
      for (var x = 0.0; x < size.width + pas; x += pas) {
        final c = Offset(x + pas / 2, y + pas / 2);
        final etoile = Path()
          ..moveTo(c.dx, c.dy - 14)
          ..lineTo(c.dx + 4, c.dy - 4)
          ..lineTo(c.dx + 14, c.dy)
          ..lineTo(c.dx + 4, c.dy + 4)
          ..lineTo(c.dx, c.dy + 14)
          ..lineTo(c.dx - 4, c.dy + 4)
          ..lineTo(c.dx - 14, c.dy)
          ..lineTo(c.dx - 4, c.dy - 4)
          ..close();
        canvas.drawPath(etoile, p);
      }
    }
  }

  @override
  bool shouldRepaint(covariant ZelligePainter old) => old.couleur != couleur || old.opacite != opacite;
}
