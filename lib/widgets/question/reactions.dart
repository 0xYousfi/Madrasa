part of '../question_choix.dart';

// Les réactions à une réponse (maquettes 2 à 4) : la tuile, les étoiles, le bandeau.

/// L'état d'une tuile de réponse.
enum EtatTuile { libre, lu, juste, faux, efface }

/// Une réponse : une tuile blanche avec son épaisseur. Juste : elle devient verte, rebondit,
/// et des étoiles jaillissent. Fausse : elle se secoue doucement et devient couleur sable
/// (jamais rouge) ; la bonne s'allume en vert. Les autres s'effacent.
class TuileReponse extends StatelessWidget {
  const TuileReponse(
      {super.key, required this.texte, required this.etat, required this.grande, required this.onTap, this.fete = false});

  final String texte;
  final EtatTuile etat;

  /// L'enfant a trouvé : les étoiles jaillissent (pas quand on montre la bonne après une erreur).
  final bool fete;
  final bool grande;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final reduit = MediaQuery.of(context).disableAnimations;
    final (fond, bord, epaisseur, encre) = switch (etat) {
      EtatTuile.libre || EtatTuile.efface => (Colors.white, const Color(0xFFF0E2D0), const Color(0xFFEADBC6), AppColors.ink),
      EtatTuile.lu => (const Color(0xFFF3F7FF), const Color(0xFF4C7BD0), const Color(0xFFBFD0F2), AppColors.ink),
      EtatTuile.juste => (const Color(0xFFE3F4E8), const Color(0xFF2E8B57), const Color(0xFF2E8B57), const Color(0xFF1F6F4A)),
      EtatTuile.faux => (const Color(0xFFFFF1E0), const Color(0xFFE8C9A0), const Color(0xFFE2C29A), const Color(0xFFB98A5A)),
    };
    final arabe = RegExp(r'[؀-ۿ]').hasMatch(texte);
    final style = arabe
        ? arabeGrand(grande ? 54 : 30).copyWith(color: encre)
        : (grande ? titleStyle(28, color: encre) : bodyStyle(17, weight: FontWeight.w800, color: encre));
    Widget tuile = AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      height: grande ? 132 : null,
      padding: grande ? EdgeInsets.zero : const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      alignment: grande ? Alignment.center : Alignment.centerLeft,
      decoration: BoxDecoration(
        color: fond,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: bord, width: etat == EtatTuile.juste ? 3 : 2),
        boxShadow: [BoxShadow(color: epaisseur, offset: const Offset(0, 6))],
      ),
      child: Text(texte,
          textAlign: grande ? TextAlign.center : TextAlign.start,
          textDirection: arabe ? TextDirection.rtl : null,
          style: style),
    );
    if (!reduit && fete) {
      tuile = Stack(
        clipBehavior: Clip.none,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 600),
            builder: (context, t, child) {
              // Boing : un peu plus grand, un peu plus petit, puis sa taille.
              final k = t < 0.3 ? 1 + 0.14 * t / 0.3 : (t < 0.55 ? 1.14 - 0.18 * (t - 0.3) / 0.25 : 0.96 + 0.04 * (t - 0.55) / 0.45);
              return Transform.scale(scale: k, child: child);
            },
            child: tuile,
          ),
          const Positioned.fill(child: IgnorePointer(child: Jaillit())),
        ],
      );
    } else if (!reduit && etat == EtatTuile.faux) {
      tuile = TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 450),
        builder: (context, t, child) =>
            Transform.translate(offset: Offset(7 * math.sin(t * math.pi * 4) * (1 - t), 0), child: child),
        child: tuile,
      );
    }
    return Semantics(
      button: true,
      label: switch (etat) {
        EtatTuile.juste => '$texte, la bonne réponse',
        EtatTuile.faux => '$texte, pas tout à fait',
        _ => texte,
      },
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedOpacity(
          opacity: etat == EtatTuile.efface ? 0.45 : 1,
          duration: const Duration(milliseconds: 250),
          child: ExcludeSemantics(child: tuile),
        ),
      ),
    );
  }
}

/// Des étoiles qui jaillissent de la bonne réponse.
class Jaillit extends StatelessWidget {
  const Jaillit({super.key});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 900),
        builder: (context, t, _) => CustomPaint(painter: _EtoilesPainter(t)),
      );
}

class _EtoilesPainter extends CustomPainter {
  _EtoilesPainter(this.t);

  final double t;

  static const _couleurs = [Color(0xFFFFD25A), Color(0xFF7CC46A), Color(0xFFF28FA8), Color(0xFFF5A524)];

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final c = size.center(Offset.zero);
    final fade = t < 0.25 ? t / 0.25 : (1 - t) / 0.75;
    for (var i = 0; i < 9; i++) {
      final a = i * 2 * math.pi / 9 - math.pi / 2;
      final d = (size.shortestSide * 0.35 + 70) * Curves.easeOut.transform(t);
      final o = c + Offset(math.cos(a), math.sin(a)) * d;
      final r = 7.0 * (0.4 + 0.6 * t);
      final p = Paint()..color = _couleurs[i % 4].withValues(alpha: fade.clamp(0.0, 1.0));
      final star = Path();
      for (var k = 0; k < 10; k++) {
        final rr = k.isEven ? r : r * 0.45;
        final aa = k * math.pi / 5 - math.pi / 2;
        final pt = o + Offset(math.cos(aa), math.sin(aa)) * rr;
        k == 0 ? star.moveTo(pt.dx, pt.dy) : star.lineTo(pt.dx, pt.dy);
      }
      canvas.drawPath(star..close(), p);
    }
  }

  @override
  bool shouldRepaint(covariant _EtoilesPainter old) => old.t != t;
}

/// Le bandeau qui monte après la réponse. Juste : vert, « Bravo ! » et la flèche pour continuer.
/// Pas tout à fait : couleur sable, jamais rouge ; on montre la bonne, on peut la réécouter.
class BandeauReponse extends StatelessWidget {
  const BandeauReponse({
    super.key,
    required this.juste,
    required this.retour,
    required this.dernier,
    required this.reecouter,
    required this.onSuite,
    this.reessayer = false,
  });

  /// Dans une leçon, une erreur se répare : pas de bouton, l'enfant touche une autre réponse.
  final bool reessayer;

  final bool juste;
  final String retour;
  final bool dernier;
  final List<String> reecouter;
  final VoidCallback onSuite;

  @override
  Widget build(BuildContext context) {
    final reduit = MediaQuery.of(context).disableAnimations;
    const vert = Color(0xFF2E8B57);
    const sable = Color(0xFFFFE9C7);
    const brun = Color(0xFF9A4A0B);
    final suite = dernier ? 'Terminer' : 'Continuer';
    final corps = Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: juste ? vert : sable,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Semantics(
        liveRegion: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (juste)
                  Container(
                    width: 52,
                    height: 52,
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    child: const Icon(Icons.check_rounded, color: vert, size: 32),
                  )
                else
                  Semantics(
                    button: true,
                    label: 'Réécouter la bonne réponse',
                    child: GestureDetector(
                      onTap: () => Voix.jouer(reecouter),
                      child: Container(
                        width: 52,
                        height: 52,
                        decoration: const BoxDecoration(color: brun, shape: BoxShape.circle),
                        child: const Icon(Icons.volume_up_rounded, color: Colors.white, size: 26),
                      ),
                    ),
                  ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(juste ? 'Bravo !' : 'Presque !', style: titleStyle(24, color: juste ? Colors.white : brun)),
                      // « Bravo ! » est déjà écrit au-dessus : on ne le répète pas.
                      Text(retour.replaceFirst(RegExp(r'^(Bravo|Presque)\s*[!,.]\s*'), ''),
                          style: bodyStyle(15, weight: FontWeight.w700, color: juste ? Colors.white : const Color(0xFF5A3A00))),
                    ],
                  ),
                ),
                if (juste) ...[
                  const SizedBox(width: 10),
                  Semantics(
                    button: true,
                    label: suite,
                    child: GestureDetector(
                      onTap: onSuite,
                      child: Container(
                        width: 56,
                        height: 56,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [BoxShadow(color: Color(0xFF1F6F4A), offset: Offset(0, 4))],
                        ),
                        child: const Icon(Icons.arrow_forward_rounded, color: vert, size: 30),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            if (!juste && !reessayer) ...[
              const SizedBox(height: 14),
              PillButton(label: suite, background: brun, onPressed: onSuite),
            ],
          ],
        ),
      ),
    );
    if (reduit) return corps;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOut,
      builder: (context, t, child) =>
          Opacity(opacity: t.clamp(0.0, 1.0), child: Transform.translate(offset: Offset(0, 14 * (1 - t)), child: child)),
      child: corps,
    );
  }
}
